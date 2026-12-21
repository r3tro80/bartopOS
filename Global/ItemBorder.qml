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

Item {
    id: root

    property bool selected: false
    property string gameTitle: ""
    property var titleViewport
    property var delegateItem
    // Il titolo non segue l'animazione del bordo. Ai lati si sposta verso l'interno.
    function titleOffset(labelWidth, scrollX, delegateX, delegateWidth) {
        if (!titleViewport || !delegateItem) return 0;
        var center = root.mapToItem(titleViewport, root.width / 2, 0).x;
        var margin = vpx(3);
        return Math.max(margin + labelWidth / 2 - center,
            Math.min(0, titleViewport.width - margin - labelWidth / 2 - center));
    }
    property real cornerRadius: vpx(12)

    FocusOutline {
        id: selectionOutline
        anchors.fill: parent
        focused: root.selected
        cornerRadius: root.cornerRadius
    }

    // Capsula bianca fissa, più larga della copertina quando serve.
    Rectangle {
        id: titlecontainer
        width: Math.max(0, Math.min(root.width * 1.30, bubbletitle.implicitWidth + vpx(20),
            root.titleViewport ? Math.max(0, root.titleViewport.width - vpx(6)) : root.width * 1.30))
        height: bubbletitle.implicitHeight + vpx(8)
        color: theme.titleBackground
        anchors.top: parent.bottom
        anchors.topMargin: vpx(-16)
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: root.titleOffset(width, root.titleViewport ? root.titleViewport.contentX : 0,
            root.delegateItem ? root.delegateItem.x : 0, root.delegateItem ? root.delegateItem.width : 0)
        radius: height / 2
        visible: root.selected && root.gameTitle !== ""

        Text {
            id: bubbletitle
            anchors.fill: parent
            anchors.leftMargin: vpx(10)
            anchors.rightMargin: vpx(10)
            text: root.gameTitle
            color: theme.titleText
            font.family: subtitleFont.name
            font.pixelSize: vpx(14)
            font.bold: true
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }
}
