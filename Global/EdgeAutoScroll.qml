// bartopOS — scorrimento per sosta del puntatore ai bordi, GPL-3.0-or-later.
import QtQuick 2.7

Item {
    id: scroller
    property Item coordinateRoot
    property var owner
    property bool permitted: false
    property var collectionIdentity
    property string navigationContext: ""
    property real helpTop: 0
    property int direction: 0
    property real speed: 0
    property real stepElapsed: 0
    property real lastTickTime: 0
    // Se Pegasus non ha ancora emesso una ripetizione, usa 65 ms.
    property real navigationRepeatPeriod: 65
    property real lastRepeatTime: 0
    property int lastRepeatDirection: 0
    property var repeatSamples: []
    readonly property bool engaged: direction !== 0
    visible: false

    // La zona è relativa all'area utile: il fondo si estende anche alla guida.
    // Nessuna attivazione nella barra filtri o nel pannello informativo.
    function zoneAt(x, y, left, top, width, bottom, screenBottom) {
        var zone = (bottom - top) * 0.15;
        if (width <= 0 || zone <= 0 || x < left || x >= left + width ||
                y < top || y >= screenBottom) return { direction: 0, speed: 0 };
        var distance = 0;
        var sign = 0;
        if (y < top + zone) {
            sign = -1;
            distance = (top + zone - y) / zone;
        } else if (y >= bottom - zone) {
            sign = 1;
            distance = (y - (bottom - zone)) / zone;
        }
        // Curva lineare, dal 25% al 100%, senza discontinuità nella zona.
        return { direction: sign, speed: sign ? 0.25 + 0.75 * Math.max(0, Math.min(1, distance)) : 0 };
    }

    function cancel() {
        if (dwell) dwell.stop();
        if (repeatStep) repeatStep.stop();
        direction = 0;
        speed = 0;
        stepElapsed = 0;
        lastTickTime = 0;
    }

    // Invocato esclusivamente da un reale movimento del mouse.
    // Il cambio di velocità non azzera l'attesa se si resta nello stesso bordo.
    function updatePosition(x, y) {
        if (!permitted || !owner || !owner.edgeScrollViewport || !coordinateRoot) {
            cancel();
            return false;
        }
        var view = owner.edgeScrollViewport;
        var origin = view.mapToItem(coordinateRoot, 0, 0);
        var bottom = Math.min(origin.y + view.height, helpTop);
        var zone = zoneAt(x, y, origin.x, origin.y, view.width, bottom, coordinateRoot.height);
        if (!zone.direction) {
            cancel();
            return false;
        }
        if (direction !== zone.direction) {
            cancel();
            speed = zone.speed;
            direction = zone.direction;
            dwell.start();
        } else {
            speed = zone.speed;
        }
        return true;
    }

    function advance() {
        if (!permitted || !owner || !direction || !owner.edgeScrollStep(direction)) {
            cancel();
            return false;
        }
        return true;
    }

    // Misura gli eventi di ripetizione effettivi della navigazione verticale.
    // Ignora il ritardo iniziale, i cambi di direzione e le pause.
    function observeNavigationRepeat(sign, repeated, now) {
        if (!repeated || sign !== lastRepeatDirection) {
            repeatSamples = [];
            lastRepeatTime = 0;
            lastRepeatDirection = sign;
        }
        if (!repeated) return;
        var delta = now - lastRepeatTime;
        if (lastRepeatTime > 0 && delta >= 25 && delta <= 250) {
            var samples = repeatSamples.concat([delta]).slice(-5);
            repeatSamples = samples;
            if (samples.length >= 3) {
                var sorted = samples.slice().sort(function(a, b) { return a - b; });
                navigationRepeatPeriod = sorted[Math.floor(sorted.length / 2)];
            }
        } else {
            repeatSamples = [];
        }
        lastRepeatTime = now;
    }

    // Mantiene l'ingresso lento (600 ms) e raggiunge la velocità effettiva
    // del joystick al bordo. La curva quadratica privilegia il controllo.
    function periodForSpeed(value, navigationPeriod) {
        var depth = Math.max(0, Math.min(1, (value - 0.25) / 0.75));
        var fastest = Math.max(25, Math.min(250, navigationPeriod));
        return 1 / (1 / 600 + (1 / fastest - 1 / 600) * depth * depth);
    }

    // Clock a frame: usa il tempo realmente trascorso e non recupera
    // più passi nello stesso frame, per evitare salti dopo un rallentamento.
    function tick(now) {
        var elapsed = Math.max(0, now - lastTickTime);
        lastTickTime = now;
        repeatTick(elapsed);
    }

    function repeatTick(milliseconds) {
        if (!permitted || !direction) { cancel(); return; }
        var period = periodForSpeed(speed, navigationRepeatPeriod);
        stepElapsed = Math.min(period + 16, stepElapsed + Math.max(0, milliseconds));
        if (stepElapsed < period) return;
        stepElapsed -= period;
        advance();
    }

    onOwnerChanged: cancel()
    onCollectionIdentityChanged: cancel()
    onNavigationContextChanged: cancel()
    onPermittedChanged: if (!permitted) cancel()

    Timer {
        id: dwell
        interval: 250
        repeat: false
        onTriggered: if (scroller.advance()) {
            scroller.lastTickTime = Date.now();
            repeatStep.start();
        }
    }
    Timer {
        id: repeatStep
        interval: 16
        repeat: true
        onTriggered: scroller.tick(Date.now())
    }
}
