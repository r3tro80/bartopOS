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

    readonly property alias games: gamesFiltered
    property var collection: currentCollection
    // Numero di giochi prima del filtro preferiti: distingue i due stati vuoti.
    readonly property int sourceCount: collection && collection.games ? collection.games.count : 0
    // Accede solo agli indici realmente esposti dal modello finale.
    function currentGame(index) {
        if (index < 0 || index >= gamesFiltered.count || !collection || !collection.games)
            return null;
        var sourceIndex = gamesFiltered.mapToSource(index);
        return sourceIndex >= 0 && sourceIndex < collection.games.count ? collection.games.get(sourceIndex) : null;
    }
    property int max

    SortFilterProxyModel {
        id: gamesFiltered

        sourceModel: collection ? collection.games : null
        filters: [
            ValueFilter { roleName: "favorite"; value: true; enabled: showFavs },
            IndexFilter { maximumIndex: max - 1; enabled: max }
        ]
        sorters: [
            RoleSorter { roleName: sortByFilter[sortByIndex]; sortOrder: orderBy }
        ]
    }
}
