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

import QtQuick 2.7
import "../utils.js" as Utils

Item {
    id: root

    Component {
        id: buttonhelpDelegate
        Row {
            spacing: 10
            ThemedIcon {
                property string buttonCode: Utils.processButtonArt(button)
                iconSource: !buttonCode ? "" : "../assets/images/controller/" + buttonCode
                        + (settings.HelpButtonsStyle === "Arcade" ? "-arcade.png" : "-gamepad.png")
                width: vpx(30)
                height: vpx(30)
                asynchronous: true
            }
            Text {
                // Home e Grid usano preferenze indipendenti; modelli statici.
                text: name === "Select game" ?
                      (settings.HomeGameAction === "Launch game" ? "Launch game" : "View details") :
                      (name === "View details" && settings.GridGameAction === "Launch game" ?
                       "Launch game" : name)
                font.family: subtitleFont.name
                font.pixelSize: vpx(16)
                color: theme.text
                height: parent.height
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    ListView {
        // Nessun trascinamento nativo; tastiera e puntatore usano gli stessi indici.
        interactive: false
        keyNavigationEnabled: true
        anchors.fill: parent
        model: currentHelpbarModel
        delegate: buttonhelpDelegate
        orientation: ListView.Horizontal
        layoutDirection: Qt.RightToLeft
        spacing: vpx(20)
    }

    visible: currentHelpbarModel ? true : false

}
