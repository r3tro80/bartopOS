// bartopOS — anteprime multimediali, GPL-3.0-or-later.
import QtQuick 2.8
import QtMultimedia 5.9

Item {
    id: preview

    property string mediaSource: ""
    property string posterSource: ""
    property string contextLabel: "preview"
    property int delay: 600
    property bool requested: false
    property bool muted: true
    property int fillMode: VideoOutput.PreserveAspectCrop
    // La Wheel conserva le proporzioni del poster come quelle del video.
    property int posterFillMode: Image.PreserveAspectCrop
    property bool loop: true
    signal playbackFinished()
    property bool ready: false
    property bool failed: false
    property bool initialized: false
    property bool retiring: false
    property int sessionNumber: 0
    property int lastProgress: -1
    property int nextLogPosition: 1000
    readonly property bool wanted: requested && visible && mediaSource !== "" &&
                                    Qt.application.state === Qt.ApplicationActive

    property bool trackBounds: false
    // Solo Wheel: evita il contentRect provvisorio grande quanto il viewport.
    property bool fitBoundsFromSource: false
    readonly property rect paintedRect: trackBounds ? videoBounds() : Qt.rect(0, 0, 0, 0)

    function videoBounds() {
        var item = playerLoader.item;
        if (!item || !ready) return Qt.rect(0, 0, 0, 0);
        var bounds = item.output.contentRect;
        if (!fitBoundsFromSource && bounds && bounds.width > 0 && bounds.height > 0) return bounds;
        var resolution = item.output.sourceRect;
        if (!resolution || !resolution.width || !resolution.height)
            return Qt.rect(0, 0, 0, 0);
        var scale = Math.min(width / resolution.width, height / resolution.height);
        var w = resolution.width * scale;
        var h = resolution.height * scale;
        return Qt.rect((width - w) / 2, (height - h) / 2, w, h);
    }

    // Log limitato agli eventi e a pochi campioni della posizione.
    function logEvent(message) {
        debugLog("video [" + contextLabel + " #" + sessionNumber + "] " +
                 message + " source=" + mediaSource);
    }

    function logState(message) {
        if (!debugEnabled || !playerLoader || !playerLoader.item) return;
        var item = playerLoader.item;
        var player = item.player;
        var r = item.output.sourceRect;
        var metadata = player.metaData;
        var resolution = metadata ? metadata.resolution : null;
        logEvent(message + " status=" + player.status + " state=" + player.playbackState +
                 " audio=" + player.hasAudio + " video=" + player.hasVideo +
                 " sourceRect=" + r.width + "x" + r.height +
                 " resolution=" + (resolution ? resolution.width + "x" + resolution.height : "?") +
                 " codec=" + (metadata ? metadata.videoCodec : "?") +
                 " fps=" + (metadata ? metadata.videoFrameRate : "?") +
                 " position=" + player.position + "/" + player.duration +
                 " buffer=" + player.bufferProgress + " actualSource=" + player.source);
    }

    // Invalida gli eventi prima di fermare il backend. Il Loader non
    // conserva il decoder o la superficie tra due selezioni.
    function cancel() {
        if (delayTimer) delayTimer.stop();
        retiring = true;
        ready = false;
        if (playerLoader && playerLoader.item) {
            logState("stop / release");
            playerLoader.item.player.stop();
            playerLoader.item.player.source = "";
        } else if (playerLoader && playerLoader.active) logEvent("cancel loading");
        if (playerLoader) playerLoader.active = false;
        retiring = false;
    }

    function refresh() {
        if (!initialized) return;
        cancel();
        failed = false;
        if (wanted) delayTimer.restart();
    }

    onMediaSourceChanged: refresh()
    onWantedChanged: refresh()
    Component.onCompleted: {
        initialized = true;
        refresh();
    }
    Component.onDestruction: {
        initialized = false;
        cancel();
    }

    function start() {
        if (!wanted || !playerLoader.item || retiring || failed) return;
        sessionNumber++;
        lastProgress = -1;
        nextLogPosition = 1000;
        logEvent("create / start graphicsApi=" + GraphicsInfo.api +
                 " muted=" + muted + " loop=" + loop + " viewport=" + width + "x" + height);
        playerLoader.item.player.source = mediaSource;
        if (!retiring && wanted && !failed) playerLoader.item.player.play();
    }

    // Registra soltanto gli errori espliciti del backend. Il poster
    // rimane visibile; nessuna ripartenza o controllo a tempo.
    // Il rilascio del player segue il normale cambio di selezione.
    function fail(message) {
        if (!wanted || retiring || failed) return;
        logEvent("error " + message);
        logState("error snapshot");
        failed = true;
        ready = false;
    }

    // Il ciclo normale è gestito da Qt Multimedia, senza ricreare il decoder.
    function finish() {
        if (!wanted || retiring) return;
        logState("end of media");
        lastProgress = -1;
        nextLogPosition = 1000;
        // Fine non-loop: chi ascolta può passare al media successivo.
        if (!loop) playbackFinished();
    }

    // Traccia video + formato sorgente + avanzamento sono indizi di
    // avvio, NON una garanzia che ogni fotogramma sia stato dipinto.
    function evaluate() {
        if (!wanted || retiring || failed || !playerLoader.item) return;
        var item = playerLoader.item;
        var player = item.player;
        var r = item.output.sourceRect;
        if (String(player.source) === "") return;
        // Un loop o un seek può riportare indietro la posizione.
        if (player.position < lastProgress) {
            lastProgress = -1;
            nextLogPosition = 1000;
        }
        if (player.position > lastProgress && player.position > 0) {
            lastProgress = player.position;
            if (player.hasVideo && r.width > 0 && r.height > 0 &&
                    player.playbackState === MediaPlayer.PlayingState) {
                if (!ready) {
                    ready = true;
                    logState("video format ready (render not verified)");
                }
            }
            if (player.position >= nextLogPosition) {
                logState("progress");
                nextLogPosition = player.position < 5000 ? 5000 :
                    player.position < 15000 ? 15000 : player.position + 15000;
            }
        }
        // Il formato video può arrivare dopo il primo avanzamento audio.
        if (!ready && player.position > 0 && player.hasVideo &&
                r.width > 0 && r.height > 0 &&
                player.playbackState === MediaPlayer.PlayingState) {
            ready = true;
            logState("video format ready (render not verified)");
        }
    }

    // Poster sotto la superficie: se questa è trasparente, non resta
    // un buco nella carta. Il chiamante conserva il poster fino a ready.
    Image {
        anchors.fill: parent
        source: playerLoader.active ? preview.posterSource : ""
        fillMode: preview.posterFillMode
        asynchronous: true
        sourceSize: Qt.size(Math.max(1, width), Math.max(1, height))
    }

    // Debounce della selezione, non un meccanismo di recupero.
    Timer {
        id: delayTimer
        interval: preview.delay
        repeat: false
        onTriggered: if (preview.wanted && !preview.failed)
            playerLoader.active = true
    }

    Loader {
        id: playerLoader
        anchors.fill: parent
        active: false
        asynchronous: true
        visible: !preview.failed
        // La superficie resta visibile già prima di play(): non cambia
        // il suo stato grafico in risposta al primo avanzamento audio.
        sourceComponent: videoComponent
        onLoaded: preview.start()
        onStatusChanged: if (status === Loader.Error) preview.fail("loader error")
    }

    Component {
        id: videoComponent
        Item {
            property alias player: mediaPlayer
            property alias output: videoOutput

            MediaPlayer {
                id: mediaPlayer
                autoPlay: false
                notifyInterval: 250
                muted: preview.muted
                loops: preview.loop ? MediaPlayer.Infinite : 1
                onPositionChanged: preview.evaluate()
                onHasVideoChanged: {
                    preview.logState("video track changed");
                    preview.evaluate();
                }
                onHasAudioChanged: preview.logState("audio track changed")
                onDurationChanged: preview.logState("duration changed")
                onPlaybackStateChanged: preview.logState("playback state changed")
                onStatusChanged: {
                    preview.logState("media status changed");
                    if (status === MediaPlayer.EndOfMedia) preview.finish();
                    else if (status === MediaPlayer.InvalidMedia) preview.fail("invalid media");
                }
                onError: preview.fail("backend " + error + ": " + errorString)
            }

            VideoOutput {
                id: videoOutput
                anchors.fill: parent
                source: mediaPlayer
                fillMode: preview.fillMode
                onSourceRectChanged: {
                    preview.logState("surface format changed");
                    preview.evaluate();
                }
            }
        }
    }
}
