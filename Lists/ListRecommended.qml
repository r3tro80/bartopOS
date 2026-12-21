// gameOS theme
// Copyright (C) 2018-2020 Seth Powell
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program. If not, see <http://www.gnu.org/licenses/>.

import QtQuick 2.0
import SortFilterProxyModel 0.2

Item {
    id: root

    readonly property var games: gamesFiltered
    // Accede solo agli indici realmente esposti dal modello finale.
    function currentGame(index) {
        if (index < 0 || index >= gamesFiltered.count || !api.allGames)
            return null;
        var sourceIndex = gamesFiltered.mapToSource(index);
        return sourceIndex >= 0 && sourceIndex < api.allGames.count ? api.allGames.get(sourceIndex) : null;
    }
    // Il campione è posseduto dal tema e condiviso durante la sessione.
    property var randomIndices: ({})

    SortFilterProxyModel {
        id: gamesFiltered
        sourceModel: api.allGames
        sorters: RoleSorter { roleName: "rating"; sortOrder: Qt.DescendingOrder; }
        filters: ExpressionFilter {
            expression: {
                return !!randomIndices[model.index.toString()];
            }
        }
    }

    property var collection: {
        return {
            name:       "Recommended Games",
            shortName:  "recommended",
            games:      gamesFiltered
        }
    }
}
