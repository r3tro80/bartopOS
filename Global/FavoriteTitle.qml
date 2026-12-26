// bartopOS — titolo con cuore inline, GPL-3.0-or-later.
import QtQuick 2.7

Item {
    id: heading
    property var gameData
    property bool centered: false
    property alias font: label.font
    property alias wrapMode: label.wrapMode
    property alias maximumLineCount: label.maximumLineCount
    property alias elide: label.elide
    property alias fontSizeMode: label.fontSizeMode
    property alias minimumPixelSize: label.minimumPixelSize
    property alias style: label.style
    property alias styleColor: label.styleColor
    readonly property real gap: vpx(6)
    implicitHeight: Math.max(label.implicitHeight, heart.height)
    height: implicitHeight

    // La larghezza del layout è l'intero spazio disponibile, non una
    // misura approssimata del testo. Il cuore segue la larghezza dipinta.
    Text {
        id: label
        text: heading.gameData ? heading.gameData.title : ""
        color: theme.text
        font.family: titleFont.name
        font.bold: true
        width: Math.max(0, heading.width - heart.width - heading.gap)
        height: heading.height
        x: 0
        textFormat: Text.PlainText
        horizontalAlignment: heading.centered ? Text.AlignHCenter : Text.AlignLeft
        verticalAlignment: heading.centered ? Text.AlignVCenter : Text.AlignTop
        elide: Text.ElideRight
    }
    FavoriteHeart {
        id: heart
        gameData: heading.gameData
        x: label.x + (heading.centered ?
            (label.width + Math.min(label.width, label.contentWidth)) / 2 :
            Math.min(label.width, label.contentWidth)) + heading.gap
        y: heading.centered ? (heading.height - height) / 2 :
            Math.max(0, (Math.min(label.implicitHeight, label.font.pixelSize * 1.25) - height) / 2)
    }
}
