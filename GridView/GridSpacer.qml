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
import "../utils.js" as Utils
Image {
    id: root

    // Misura una copertina per ricavare le proporzioni della griglia
    // Cerca una copertina tra i primi cinque giochi della collezione
    property var fakesource: {
        for (var i = 0; currentCollection && i < Math.min(5, currentCollection.games.count); i++)
        {
            var gamesource = currentCollection.games.get(i);
            if (Utils.boxArt(gamesource) !== "")
            {
                return Utils.boxArt(gamesource);
            }
        }
    }

    sourceSize { width: 50; height: 50 }
    fillMode: Image.PreserveAspectFit
    source: fakesource ? fakesource : ""
    asynchronous: true
    visible: false
}
