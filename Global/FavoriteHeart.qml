// bartopOS — cuore dei preferiti condiviso, GPL-3.0-or-later.
import QtQuick 2.7

Item {
    id: heart
    property var gameData
    property bool interactive: true
    property real glyphInset: vpx(4)
    readonly property bool filled: !!gameData && gameData.favorite
    property color favoriteColor: theme.accent
    readonly property color heartColor: filled ? favoriteColor : theme.text
    width: vpx(32)
    height: width
    visible: !!gameData

    // Tracciato vettoriale: stessa tinta esatta anche con renderer software.
    Canvas {
        id: glyph
        anchors.fill: parent
        anchors.margins: heart.glyphInset
        opacity: heart.filled ? 1 : 0.4
        property bool filled: heart.filled
        property color tint: heart.heartColor
        onFilledChanged: requestPaint()
        onTintChanged: requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onVisibleChanged: if (visible) requestPaint()
        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            ctx.clearRect(0, 0, width, height);
            ctx.scale(width / 24, height / 24);
            ctx.beginPath();
            ctx.moveTo(12, 21);
            ctx.bezierCurveTo(10, 19, 2, 13, 2, 8);
            ctx.bezierCurveTo(2, 2, 9, 1, 12, 6);
            ctx.bezierCurveTo(15, 1, 22, 2, 22, 8);
            ctx.bezierCurveTo(22, 13, 14, 19, 12, 21);
            ctx.closePath();
            ctx.lineJoin = "round";
            if (filled) {
                ctx.fillStyle = tint;
                ctx.fill();
            } else {
                ctx.strokeStyle = tint;
                ctx.lineWidth = 1.65;
                ctx.stroke();
            }
        }
    }

    Loader {
        anchors.fill: parent
        active: heart.interactive
        sourceComponent: PointerTarget {
            priority: 18
            hoverable: false
            onClicked: {
                var game = heart.gameData;
                if (game) {
                    sfxToggle.play();
                    game.favorite = !game.favorite;
                }
            }
        }
    }
}
