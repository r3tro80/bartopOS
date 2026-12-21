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

import QtQuick 2.8

Item {
    id: root

    // Duplicazione intenzionale: importare utils.js in ogni delegate causava crash.
    function steamAppID (gameData) {
        return String(gameData.assets.boxFront).replace(/header\.jpg(?:[?#].*)?$/i, "").replace(/\/$/, "");
    }
    function steamBoxArt(gameData) {
        return steamAppID(gameData) + '/library_600x900_2x.jpg';
    }
    function boxArt(data) {
        if (data != null) {
            if (data.assets.boxFront.includes("/header.jpg"))
            return steamBoxArt(data);
            else {
            if (data.assets.boxFront != "")
                return data.assets.boxFront;
            else if (data.assets.poster != "")
                return data.assets.poster;
            else if (data.assets.banner != "")
                return data.assets.banner;
            else if (data.assets.tile != "")
                return data.assets.tile;
            else if (data.assets.cartridge != "")
                return data.assets.cartridge;
            else if (data.assets.logo != "")
                return data.assets.logo;
            }
        }
        return "";
    }

    property bool showInactiveTitle: true
    property var titleViewport
    property bool selected
    Behavior on scale { NumberAnimation { duration: 100 } }
    property var gameData
    property int columns: 6

    scale: selected ? 1 : inactiveArtworkScale
    z: selected ? 10 : 1

    signal activate()
    signal highlighted()

    Item
    {
        id: container

        anchors.fill: parent
        anchors.margins: vpx(6)
        clip: true
        Behavior on opacity { NumberAnimation { duration: 200 } }

        RoundedArtwork {
            id: screenshot
            anchors.fill: parent
            anchors.margins: vpx(2)

            asynchronous: true
            source: boxArt(gameData)
            sourceSize: Qt.size(root.width, root.height)
            fillMode: Image.PreserveAspectFit
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter

            Rectangle {
                id: favicon

                anchors {
                    right: parent.right; rightMargin: (parent.width - Math.min(parent.width, parent.paintedWidth)) / 2 + vpx(7);
                    top: parent.top; topMargin: (parent.height - Math.min(parent.height, parent.paintedHeight)) / 2 + vpx(7)
                }
                width: vpx(20)
                height: width
                radius: width/2
                color: theme.accent
                visible: !!gameData && gameData.favorite
                ThemedIcon {
                    tintColor: theme.accentText
                    iconSource: "../assets/images/favicon.svg"
                    asynchronous: true
                    anchors.fill: parent
                    anchors.margins: vpx(4)
                }
            }
        }

    }

    Loader {
        active: selected
        anchors.centerIn: container
        width: screenshot.status === Image.Ready ? Math.min(screenshot.width, screenshot.paintedWidth) : screenshot.width
        height: screenshot.status === Image.Ready ? Math.min(screenshot.height, screenshot.paintedHeight) : screenshot.height
        sourceComponent: border
        asynchronous: true
    }

    Component {
        id: border

        ItemBorder {
            selected: root.selected
            gameTitle: root.gameData ? root.gameData.title : ""
            cornerRadius: screenshot.radius
            titleViewport: root.titleViewport
            delegateItem: root
        }
    }

    Text {
        id: title

        text: modelData ? modelData.title : ''
        color: theme.text
        font {
            family: subtitleFont.name
            pixelSize: vpx(12)
            bold: true
        }

        elide: Text.ElideRight
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter

        anchors {
            top: container.bottom; topMargin: vpx(8)
            left: parent.left; right: parent.right
        }

        opacity: 0.5
        visible: root.showInactiveTitle && !selected
    }

    Text {
        id: platformname

        text: gameData ? gameData.title : ""
        anchors { fill: parent; margins: vpx(10) }
        color: "white"
        scale: selected ? 1.1 : 1
        Behavior on opacity { NumberAnimation { duration: 100 } }
        font.pixelSize: vpx(18)
        font.family: subtitleFont.name
        font.bold: true
        style: Text.Outline; styleColor: theme.main
        visible: screenshot.status === Image.Null || screenshot.status === Image.Error
        anchors.centerIn: parent
        elide: Text.ElideRight
        wrapMode: Text.WordWrap
        lineHeight: 0.8
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Loader {
        id: spinnerloader

        anchors.centerIn: parent
        active: screenshot.status === Image.Loading
        sourceComponent: loaderspinner
    }

    Component {
        id: loaderspinner

        Image {
            source: "../assets/images/loading.png"
            width: vpx(50)
            height: vpx(50)
            asynchronous: true
            sourceSize { width: vpx(50); height: vpx(50) }
            RotationAnimator on rotation {
                loops: Animator.Infinite;
                from: 0;
                to: 360;
                duration: 500
            }
        }
    }

    // Gestione input della lista
    Keys.onPressed: { noteKeyboardInput();
        // Conferma
        if (api.keys.isAccept(event) && !event.isAutoRepeat) {
            event.accepted = true;
            activate();
        }
    }

}
