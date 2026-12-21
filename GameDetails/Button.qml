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
import "../Global"

FocusScope {
    id: root

    property bool selected
    property alias text: buttonlabel.text
    property alias icon: buttonicon.iconSource
    property bool accentFill: false
    property real iconSize: vpx(20)
    property real buttonMargin: vpx(25)
    readonly property real focusGutter: vpx(7)
    width: container.width + 2 * focusGutter

    signal activated
    signal highlighted

    Rectangle {
        id: container
        anchors.centerIn: parent

        width: (buttonlabel.text !== "") ? buttonlabel.x + buttonlabel.contentWidth + buttonMargin : height
        height: vpx(50)
        color: root.accentFill ? theme.accent : "transparent"
        radius: height/2
        border.width: 0

        FocusOutline {
            anchors.fill: parent
            anchors.margins: -vpx(2)
            focused: root.selected
            cornerRadius: parent.radius + vpx(2)
            z: 2
        }

        ThemedIcon {
            id: buttonicon

            tintColor: root.accentFill ? theme.accentText : theme.text
            iconSource: "../assets/images/icon_play.svg"
            width: root.iconSize
            height: parent.height - vpx(30)
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            property real iconMargin: buttonlabel.text === "" ? (parent.width - width) / 2 : buttonMargin
            anchors { left: parent.left; leftMargin: iconMargin }
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            id: buttonlabel

            font.family: subtitleFont.name
            font.pixelSize: vpx(16)
            font.bold: true
            color: root.accentFill ? theme.accentText : theme.text
            visible: text !== ""

            anchors { left: buttonicon.right; leftMargin: vpx(15) }
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    // Gestione input
    Keys.onPressed: { noteKeyboardInput();
        if (api.keys.isAccept(event) && !event.isAutoRepeat) {
            event.accepted = true;
            activated();
        }
    }

}
