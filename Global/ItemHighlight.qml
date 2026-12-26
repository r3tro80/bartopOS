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
import QtGraphicalEffects 1.0

Item {
    id: root

    property var game
    property string previewContext: "thumbnail"
    property bool selected
    property bool boxArt
    property bool homeContext: false
    property bool playVideo: (homeContext ? settings.HomeAllowThumbVideo : settings.GridAllowThumbVideo) === "Yes" && !boxArt
    readonly property bool previewPlaying: preview.ready

    Item {
        id: videocontainer

        anchors.fill: parent
        anchors.margins: vpx(3)
        clip: true

        // La maschera è predisposta prima dell'avvio del decoder, non
        // cambia al primo fotogramma. Stesso raggio delle miniature statiche.
        layer.enabled: root.selected && root.playVideo && GraphicsInfo.api === GraphicsInfo.OpenGL
        layer.effect: OpacityMask {
            maskSource: Rectangle {
                width: videocontainer.width
                height: videocontainer.height
                radius: vpx(12)
                antialiasing: true
            }
        }

        PreviewPlayer {
            id: preview
            contextLabel: root.previewContext
            posterSource: game ? game.assets.screenshots[0] || game.assets.background || "" : ""
            anchors.fill: parent
            requested: root.selected && root.playVideo
            mediaSource: game && game.assets.videoList.length ? game.assets.videoList[0] : ""
            muted: (root.homeContext ? settings.HomeThumbVideoAudio : settings.GridThumbVideoAudio) === "No"
        }
    }
}
