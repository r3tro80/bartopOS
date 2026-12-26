// bartopOS — descrizione a scorrimento lento solo se eccede lo spazio, GPL-3.0-or-later.
import QtQuick 2.8
import QtGraphicalEffects 1.0

Item {
    id: description
    property var game
    property bool running: false
    readonly property alias text: label.text
    readonly property real distance: Math.max(0, label.implicitHeight - Math.max(0, height))
    property real offset: 0
    clip: true

    function resetScroll() {
        if (!scrollCycle) return;
        scrollCycle.stop();
        offset = 0;
        if (running && height > 0 && distance > 1) scrollCycle.start();
    }

    onGameChanged: resetScroll()
    onRunningChanged: resetScroll()
    onDistanceChanged: resetScroll()
    onHeightChanged: resetScroll()
    Component.onCompleted: resetScroll()

    Text {
        id: label
        y: -description.offset
        width: description.width
        text: description.game ? description.game.description || description.game.summary || "" : ""
        textFormat: Text.PlainText
        color: theme.text
        font.family: bodyFont.name
        font.pixelSize: vpx(17)
        wrapMode: Text.Wrap
        onTextChanged: description.resetScroll()
    }

    // Sfumatura alfa del solo testo (in software resta il clip).
    layer.enabled: GraphicsInfo.api === GraphicsInfo.OpenGL && distance > 1 && visible
    layer.effect: OpacityMask {
        maskSource: Item {
            width: description.width
            height: Math.max(0, description.height)
            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop { position: 0; color: description.offset > 0.5 ? "transparent" : "#ffffff" }
                    GradientStop { position: Math.min(0.5, vpx(12) / Math.max(1, description.height)); color: "#ffffff" }
                    GradientStop { position: Math.max(0.5, 1 - vpx(12) / Math.max(1, description.height)); color: "#ffffff" }
                    GradientStop { position: 1; color: description.offset < description.distance - 0.5 ? "transparent" : "#ffffff" }
                }
            }
        }
    }

    SequentialAnimation {
        id: scrollCycle
        loops: Animation.Infinite
        PauseAnimation { duration: 3000 }
        NumberAnimation {
            target: description; property: "offset"
            from: 0; to: description.distance
            duration: Math.max(1, Math.round(description.distance / Math.max(1, vpx(20)) * 1000))
            easing.type: Easing.Linear
        }
        PauseAnimation { duration: 3000 }
        NumberAnimation { target: description; property: "offset"; to: 0; duration: 0 }
    }
}
