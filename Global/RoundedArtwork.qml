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
    id: art

    property alias source: image.source
    property alias sourceSize: image.sourceSize
    property alias asynchronous: image.asynchronous
    property alias smooth: image.smooth
    property alias fillMode: image.fillMode
    readonly property alias status: image.status
    readonly property alias paintedWidth: image.paintedWidth
    readonly property alias paintedHeight: image.paintedHeight
    property real radius: vpx(12)
    property bool alignTop: false

    // Image.PreserveAspectCrop può dipingere oltre il proprio rettangolo:
    // il clip è indispensabile anche se il backend non esegue lo shader.
    clip: true

    // Qt 5 OpenGL/ANGLE: campiona direttamente la texture della copertina.
    // Sul backend software o in caso di errore mantiene l'immagine originale.
    readonly property bool accelerated: GraphicsInfo.api === GraphicsInfo.OpenGL
    readonly property bool rounded: accelerated && roundedShader.status !== ShaderEffect.Error
    readonly property bool maskFallback: accelerated && roundedShader.status === ShaderEffect.Error
    readonly property real viewportWidth: image.fillMode === Image.PreserveAspectCrop ? width :
                                          Math.min(width, image.paintedWidth)
    readonly property real viewportHeight: image.fillMode === Image.PreserveAspectCrop ? height :
                                           Math.min(height, image.paintedHeight)

    Image {
        id: image
        anchors.fill: parent
        verticalAlignment: art.alignTop ? Image.AlignTop : Image.AlignVCenter
        clip: true
        visible: !art.rounded && !art.maskFallback
    }

    ShaderEffect {
        id: roundedShader
        anchors.horizontalCenter: parent.horizontalCenter
        y: art.alignTop ? 0 : (parent.height - height) / 2
        width: Math.max(0, art.viewportWidth)
        height: Math.max(0, art.viewportHeight)
        visible: art.rounded && image.status === Image.Ready && width > 0 && height > 0

        property variant source: image
        property vector2d artworkSize: Qt.vector2d(Math.max(1, width), Math.max(1, height))
        property vector2d uvScale: Qt.vector2d(
            Math.min(1, width / Math.max(1, image.paintedWidth)),
            Math.min(1, height / Math.max(1, image.paintedHeight)))
        property real corner: Math.min(art.radius, width / 2, height / 2)

        fragmentShader: "varying highp vec2 qt_TexCoord0;\n" +
                        "uniform sampler2D source;\n" +
                        "uniform lowp float qt_Opacity;\n" +
                        "uniform highp vec2 artworkSize;\n" +
                        "uniform highp vec2 uvScale;\n" +
                        "uniform highp float corner;\n" +
                        "\n" +
                        "void main() {\n" +
                        "highp vec2 uv = qt_TexCoord0;\n" +
                        "highp vec2 texcoord = (uv - vec2(0.5)) * uvScale + vec2(0.5);\n" +
                        "highp vec2 edge = abs((uv - vec2(0.5)) * artworkSize)\n" +
                        "- (artworkSize * 0.5 - vec2(corner));\n" +
                        "highp float d = length(max(edge, vec2(0.0)))\n" +
                        "+ min(max(edge.x, edge.y), 0.0) - corner;\n" +
                        "lowp float alpha = 1.0 - smoothstep(-0.75, 0.75, d);\n" +
                        "gl_FragColor = texture2D(source, texcoord) * alpha * qt_Opacity;\n" +
                        "}\n"
    }

    // Solo se il compilatore GLSL restituisce un errore, usa il componente
    // OpacityMask già presente nel tema. Nessun layer per la via principale.
    Loader {
        anchors.fill: parent
        active: art.maskFallback && image.status === Image.Ready
        sourceComponent: maskComponent
    }

    Component {
        id: maskComponent
        OpacityMask {
            source: image
            cached: false
            maskSource: Item {
                width: art.width
                height: art.height
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: art.alignTop ? 0 : (parent.height - height) / 2
                    width: Math.max(0, art.viewportWidth)
                    height: Math.max(0, art.viewportHeight)
                    radius: Math.min(art.radius, width / 2, height / 2)
                    antialiasing: true
                }
            }
        }
    }

}
