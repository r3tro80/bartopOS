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
    id: outline

    property bool focused: false
    property real cornerRadius: vpx(12)
    readonly property bool breathing: focused && visible && settings.AnimateHighlight === "Yes"
    property real breath: 0
    readonly property real expansion: breathing ? vpx(3) * breath : 0

    readonly property real breathOpacity: breathing ? 1 - 0.5 * breath : 1

    // Solo il contorno cambia geometria: nessun ingrandimento della copertina.
    visible: focused

    Rectangle {
        anchors.fill: parent
        anchors.margins: -outline.expansion
        radius: Math.min(outline.cornerRadius + outline.expansion, width / 2, height / 2)
        color: "transparent"
        border.width: Math.max(1, vpx(2))
        border.color: theme.focusBorder
        antialiasing: true
        opacity: outline.breathOpacity
    }

    // Ciclo del solo contorno di 1800 ms.
    SequentialAnimation on breath {
        running: outline.breathing
        loops: Animation.Infinite
        onStopped: outline.breath = 0
        NumberAnimation { from: 0; to: 1; duration: 900; easing.type: Easing.InOutSine }
        NumberAnimation { from: 1; to: 0; duration: 900; easing.type: Easing.InOutSine }
    }
}
