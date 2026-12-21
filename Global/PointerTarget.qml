// bartopOS — bersagli del puntatore opzionale, GPL-3.0-or-later.
import QtQuick 2.7

Item {
    id: target
    anchors.fill: parent
    property int priority: 10
    property bool hoverable: true
    property bool clickable: true
    property bool wheelable: false
    property bool draggable: false
    // Soltanto i bersagli della galleria possono trascinare con il suo overlay aperto.
    property bool galleryDragAllowed: false
    readonly property bool hovered: pointerHoverTarget === target
    signal dragStarted(real px, real py)
    signal dragMoved(real px, real py)
    signal dragFinished()
    property bool registered: false
    property bool initialized: false
    readonly property bool pointerEnabled: settings.EnableMouse === "Yes"
    signal pointed()
    signal clicked()
    signal scrolled(int direction)

    // Nessun bersaglio registrato quando il mouse è disattivato.
    function syncRegistration() {
        if (!initialized || registered === pointerEnabled) return;
        if (pointerEnabled) registerPointerTarget(target);
        else unregisterPointerTarget(target);
        registered = pointerEnabled;
    }
    onPointerEnabledChanged: syncRegistration()
    Component.onCompleted: {
        initialized = true;
        syncRegistration();
    }
    Component.onDestruction: if (registered) unregisterPointerTarget(target)
}
