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
import QtGraphicalEffects 1.0

Item {
    id: root

    signal activated
    signal highlighted

    property string mediaItem: ""
    property bool selected
    property real inactiveOpacity: 0.7
    property bool isVideo: /\.(mp4|webm)([?#].*)?$/i.test(mediaItem)

    z: selected ? 10 : 1

    Item {
        id: bg

        anchors.fill: parent
        anchors.margins: vpx(4)
        clip: true

        RoundedArtwork {
            anchors.fill: parent
            source: root.isVideo ? "" : root.mediaItem
            fillMode: Image.PreserveAspectCrop
            sourceSize: Qt.size(width, height)
            asynchronous: true
        }

        Rectangle {
            id: videopreview

            anchors.fill: parent
            color: theme.secondary
            radius: vpx(12)
            antialiasing: true
            visible: isVideo
        }

        Image {
            id: iconFill

            anchors.fill: parent
            source: "../assets/images/gradient.png"
            fillMode: Image.PreserveAspectCrop
            visible: false
            asynchronous: true
        }

        Image {
            id: mask

            source: "../assets/images/icon_mediaplayer.svg"
            anchors.centerIn: parent
            width: Math.min(vpx(150), parent.width * 0.85, parent.height * 0.85); height: width
            sourceSize: Qt.size(parent.width, parent.height)
            smooth: true
            fillMode: Image.PreserveAspectFit
            visible: false
            asynchronous: true
        }

        OpacityMask {
            anchors.fill: mask
            anchors.margins: mask.width * 0.2
            source: iconFill
            maskSource: mask
            visible: isVideo && !theme.light
        }

        ThemedIcon {
            anchors.fill: mask
            anchors.margins: mask.width * 0.2
            iconSource: "../assets/images/icon_mediaplayer.svg"
            tintColor: theme.text
            visible: isVideo && theme.light
        }

        Rectangle {
            anchors.fill: parent
            color: "black"
            radius: vpx(12)
            antialiasing: true
            opacity: selected ? 0 : root.inactiveOpacity
            z: selected ? 0 : 10
        }

    }

    FocusOutline {
        anchors.fill: bg
        focused: root.selected
        cornerRadius: vpx(12)
        z: 20
    }

    // Gestione input della lista
    Keys.onPressed: { noteKeyboardInput();
        // Conferma
        if (api.keys.isAccept(event) && !event.isAutoRepeat) {
            event.accepted = true;
            activated();
        }
    }

}
