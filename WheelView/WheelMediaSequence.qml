// bartopOS — sequenza media della Wheel, GPL-3.0-or-later.
import QtQuick 2.8
import QtMultimedia 5.9
import "../Global"
import "../utils.js" as Utils

Item {
    id: sequence
    property var game
    property bool running: false
    readonly property var entries: Utils.wheelMediaSequence(game, true)
    readonly property string fallbackLogo: Utils.wheelAssets(game).logo
    property bool hasMedia: false
    property bool initialized: false
    property bool switching: false
    property int currentIndex: -1
    property int pendingIndex: -1
    property var failedIndices: []
    property bool fallbackFailed: false
    property string currentKind: ""
    property string currentSource: ""
    property bool videoRequested: false
    // 0 = media visibile, 1 = media dissolto. Non disegna alcuna superficie.
    property real mediaFade: 0
    readonly property bool videoOnly: currentKind === "video" &&
        Utils.nextWheelMediaIndex(entries, currentIndex, failedIndices, true) === currentIndex

    // La selezione e la perdita del focus annullano timer, dissolvenze e decoder.
    function queueReset() {
        if (!initialized) return;
        switching = true;
        slideTimer.stop();
        failureTimer.stop();
        settleTimer.stop();
        fadeOut.stop();
        fadeIn.stop();
        videoRequested = false;
        currentKind = "";
        currentSource = "";
        currentIndex = -1;
        mediaFade = 0;
        switching = false;
        resetTimer.restart();
    }

    function resetSequence() {
        failedIndices = [];
        fallbackFailed = false;
        showEntry(Utils.nextWheelMediaIndex(entries, -1, failedIndices, running));
    }

    // Al cambio media il vecchio contenitore viene svuotato completamente.
    // Una sola superficie per volta: nessun poster sotto il video.
    function showEntry(index) {
        switching = true;
        slideTimer.stop();
        failureTimer.stop();
        settleTimer.stop();
        videoRequested = false;
        currentKind = "";
        currentSource = "";
        currentIndex = index;
        var entry = index >= 0 ? entries[index] :
            (!fallbackFailed && fallbackLogo !== "" ? {kind:"image", source:fallbackLogo} : null);
        hasMedia = !!entry;
        mediaFade = entry ? 1 : 0;
        if (entry) {
            currentKind = entry.kind;
            currentSource = entry.source;
            if (entry.kind === "video") videoRequested = running;
        }
        switching = false;
        if (currentKind === "image") settleTimer.restart();
    }

    // Il timer parte solo quando l'immagine è effettivamente disponibile.
    function settleImage() {
        if (switching || currentKind !== "image") return;
        if (still.status === Image.Ready) reveal();
        else if (still.status === Image.Error) failureTimer.restart();
    }

    function reveal() {
        if (switching || fadeIn.running || fadeOut.running) return;
        if (mediaFade > 0) fadeIn.restart();
        else scheduleSlide();
    }

    function scheduleSlide() {
        slideTimer.stop();
        if (!running || currentKind !== "image" || currentIndex < 0) return;
        var next = Utils.nextWheelMediaIndex(entries, currentIndex, failedIndices, true);
        if (next < 0 || next === currentIndex) return;
        slideTimer.interval = entries[next].kind === "video" ? 1600 : 3000;
        slideTimer.restart();
    }

    // Dissolvenza attraverso lo sfondo, quindi rimozione dell'asset uscente.
    // Il nuovo contenuto viene rivelato solo dopo il proprio caricamento.
    function advance() {
        if (switching || fadeOut.running) return;
        slideTimer.stop();
        fadeIn.stop();
        var index = Utils.nextWheelMediaIndex(entries, currentIndex, failedIndices, running);
        if (index >= 0 && index === currentIndex) {
            reveal();
            return;
        }
        pendingIndex = index;
        if (mediaFade >= 1) showEntry(pendingIndex);
        else fadeOut.restart();
    }

    // Un asset guasto si salta una sola volta per selezione, senza riavviare il decoder.
    function skipFailed() {
        if (switching || currentSource === "") return;
        if (currentIndex < 0) fallbackFailed = true;
        else if (failedIndices.indexOf(currentIndex) < 0)
            failedIndices = failedIndices.concat([currentIndex]);
        advance();
    }

    onEntriesChanged: queueReset()
    onFallbackLogoChanged: queueReset()
    onRunningChanged: queueReset()
    Component.onCompleted: {
        initialized = true;
        queueReset();
    }
    Component.onDestruction: {
        initialized = false;
        if (slideTimer) slideTimer.stop();
        if (resetTimer) resetTimer.stop();
        if (failureTimer) failureTimer.stop();
        if (settleTimer) settleTimer.stop();
        if (fadeOut) fadeOut.stop();
        if (fadeIn) fadeIn.stop();
        videoRequested = false;
    }

    Timer { id: resetTimer; interval: 0; repeat: false; onTriggered: sequence.resetSequence() }
    Timer { id: settleTimer; interval: 0; repeat: false; onTriggered: sequence.settleImage() }
    Timer { id: failureTimer; interval: 0; repeat: false; onTriggered: sequence.skipFailed() }
    Timer { id: slideTimer; interval: 3000; repeat: false; onTriggered: sequence.advance() }

    Item {
        id: stage
        anchors.fill: parent
        // Mantiene spazio per il contorno, anche con media che occupano l'intera area.
        anchors.margins: vpx(3)

        // Contenitore autonomo dell'immagine, con dissolvenza della sua cornice.
        Item {
            anchors.fill: parent
            visible: sequence.currentKind === "image"
            opacity: 1 - sequence.mediaFade

            Image {
                id: still
                anchors.fill: parent
                source: sequence.currentKind === "image" ? sequence.currentSource : ""
                visible: status === Image.Ready
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                sourceSize: Qt.size(Math.max(1, width), Math.max(1, height))
                smooth: true
                onStatusChanged: sequence.settleImage()
            }

            Rectangle {
                visible: still.status === Image.Ready && still.paintedWidth > 0 && still.paintedHeight > 0
                x: (parent.width - still.paintedWidth) / 2 - border.width
                y: (parent.height - still.paintedHeight) / 2 - border.width
                width: still.paintedWidth + border.width * 2
                height: still.paintedHeight + border.width * 2
                radius: 0
                color: "transparent"
                border.color: theme.mediaBorder
                border.width: Math.max(1, vpx(2))
            }
        }

        // Contenitore video autonomo: nessun rettangolo opaco durante l'attesa.
        // L'opacità non cambia visible, quindi il decoder può prepararsi normalmente.
        Item {
            id: videoFrame
            anchors.fill: parent
            visible: sequence.currentKind === "video"
            opacity: player.ready ? 1 - sequence.mediaFade : 0

            PreviewPlayer {
                id: player
                anchors.fill: parent
                contextLabel: "wheel sequence"
                trackBounds: true
                fitBoundsFromSource: true
                mediaSource: sequence.currentKind === "video" ? sequence.currentSource : ""
                posterSource: ""
                fillMode: VideoOutput.PreserveAspectFit
                requested: sequence.videoRequested
                muted: settings.WheelVideoPreviewAudio === "No"
                loop: sequence.videoOnly
                delay: sequence.currentIndex === 0 ? 1600 : 0
                onReadyChanged: if (ready && sequence.videoRequested) sequence.reveal()
                onFailedChanged: if (failed && sequence.videoRequested) failureTimer.restart()
                onPlaybackFinished: if (sequence.videoRequested && !sequence.videoOnly) sequence.advance()
            }

            // Cornice dissolta insieme al video, solo su proporzioni sorgente valide.
            Rectangle {
                readonly property rect bounds: player.paintedRect
                visible: player.ready && bounds.width > 0 && bounds.height > 0
                x: bounds.x - border.width
                y: bounds.y - border.width
                width: bounds.width + border.width * 2
                height: bounds.height + border.width * 2
                radius: 0
                color: "transparent"
                border.color: theme.mediaBorder
                border.width: Math.max(1, vpx(2))
            }
        }
    }

    SequentialAnimation {
        id: fadeOut
        NumberAnimation {
            target: sequence
            property: "mediaFade"
            to: 1
            duration: 180
            easing.type: Easing.InOutQuad
        }
        ScriptAction { script: sequence.showEntry(sequence.pendingIndex) }
    }

    SequentialAnimation {
        id: fadeIn
        NumberAnimation {
            target: sequence
            property: "mediaFade"
            to: 0
            duration: 220
            easing.type: Easing.InOutQuad
        }
        ScriptAction { script: sequence.scheduleSlide() }
    }
}
