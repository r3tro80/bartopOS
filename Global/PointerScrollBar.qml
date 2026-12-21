// bartopOS — barra di scorrimento senza interazione nativa Flickable.
import QtQuick 2.7
import "../utils.js" as Utils

Item {
    id: bar
    property var view
    property bool horizontal: false
    // Le piattaforme e la galleria scorrono per indici interi, senza un Flickable.
    property bool discrete: false
    property real discreteExtent: 0
    property real discreteViewport: 0
    property real discretePosition: 0
    signal positionRequested(real position)
    property bool galleryDragAllowed: false
    property bool dragging: false
    property real grabOffset: 0
    readonly property real extent: discrete ? discreteExtent : view ? (horizontal ? view.contentWidth : view.contentHeight) : 0
    readonly property real viewport: discrete ? discreteViewport : view ? (horizontal ? view.width : view.height) : 0
    readonly property real startMargin: !discrete && view ? (horizontal ? view.leftMargin : view.topMargin) : 0
    readonly property real endMargin: !discrete && view ? (horizontal ? view.rightMargin : view.bottomMargin) : 0
    readonly property real origin: !discrete && view ? (horizontal ? view.originX : view.originY) - startMargin : 0
    readonly property real offset: discrete ? discretePosition : view ? (horizontal ? view.contentX : view.contentY) - origin : 0
    readonly property real length: Math.max(0, horizontal ? width : height)
    readonly property real range: Math.max(0, extent + startMargin + endMargin - viewport)
    readonly property real handleLength: Math.min(length, Math.max(vpx(22), length * viewport / Math.max(1, viewport + range)))
    readonly property real travel: Math.max(0, length - handleLength)
    readonly property real handlePosition: range > 0 ? Math.max(0, Math.min(travel, offset / range * travel)) : 0
    visible: settings.EnableMouse === "Yes" &&
        (discrete ? discreteViewport > 0 && range > 0 : !!view && view.count > 0 && range > 1) &&
        travel > 0
    enabled: visible
    z: 12

    // Inizia anche dalla pista; sul cursore conserva il punto di presa.
    function beginDrag(position) {
        if (!visible || (!discrete && !view)) return;
        if (!discrete) view.cancelFlick();
        dragging = true;
        grabOffset = position >= handlePosition && position <= handlePosition + handleLength ?
            position - handlePosition : handleLength / 2;
        moveDrag(position);
    }

    function moveDrag(position) {
        if (!dragging || (!discrete && !view) || travel <= 0) return;
        var next = origin + Utils.scrollOffset(position, grabOffset, travel, range);
        if (discrete) positionRequested(next);
        else if (horizontal) view.contentX = next;
        else view.contentY = next;
    }

    // Floating: la pista sottile e l'impugnatura condividono theme.text.
    // Solo la grafica sfuma; il bersaglio rimane disponibile per il mouse.
    Item {
        anchors.fill: parent
        opacity: bar.dragging || target.hovered ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 180 } }

        Rectangle {
            anchors.centerIn: parent
            width: bar.horizontal ? bar.length : Math.max(2, vpx(4))
            height: bar.horizontal ? Math.max(2, vpx(4)) : bar.length
            radius: Math.min(width, height) / 2
            color: theme.text
            opacity: 0.25
        }

        Rectangle {
            id: thumb
            x: bar.horizontal ? bar.handlePosition : (bar.width - width) / 2
            y: bar.horizontal ? (bar.height - height) / 2 : bar.handlePosition
            width: bar.horizontal ? bar.handleLength : Math.max(2, vpx(14))
            height: bar.horizontal ? Math.max(2, vpx(14)) : bar.handleLength
            radius: Math.min(width, height) / 2
            color: theme.text
            opacity: bar.dragging ? 1 : 0.85
            Behavior on opacity { NumberAnimation { duration: 120 } }
        }
    }

    PointerTarget {
        id: target
        priority: 40
        draggable: true
        galleryDragAllowed: bar.galleryDragAllowed
        // Intercetta hover e click anche quando il cursore grafico è nascosto.
        onDragStarted: bar.beginDrag(bar.horizontal ? px : py)
        onDragMoved: bar.moveDrag(bar.horizontal ? px : py)
        onDragFinished: bar.dragging = false
    }
    onVisibleChanged: if (!visible) dragging = false
}
