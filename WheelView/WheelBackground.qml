// bartopOS — sfondo Wheel con trasparenza ai quattro lati, GPL-3.0-or-later.
import QtQuick 2.7

Canvas {
    id: background
    property url source: ""
    property real feather: 0.18
    // Il Canvas possiede il caricamento del proprio URL. Image.Ready di
    // un elemento esterno non è una garanzia di disponibilità nel Canvas.
    property string loadedUrl: ""
    readonly property real imageOpacity: 0.15
    readonly property bool hasBackground: loadedUrl !== "" && loadedUrl === String(source) &&
        dimensions.status === Image.Ready && String(dimensions.source) === loadedUrl
    renderTarget: Canvas.Image
    renderStrategy: Canvas.Immediate

    // Solo geometria intrinseca per PreserveAspectCrop, mai usata come
    // sorgente di drawImage. Il Canvas riceve direttamente l'URL.
    Image {
        id: dimensions
        source: background.source
        visible: false
        asynchronous: true
        onStatusChanged: background.requestPaint()
        onSourceSizeChanged: background.requestPaint()
    }

    // Il cambio sorgente invalida la risorsa precedente. Gli eventi di
    // caricamento tardivi non possono disegnare l'immagine del gioco vecchio.
    function syncSource() {
        if (!available) return;
        var next = String(source);
        if (next !== loadedUrl) {
            if (loadedUrl !== "") unloadImage(loadedUrl);
            loadedUrl = next;
            if (loadedUrl !== "") loadImage(loadedUrl);
        }
        requestPaint();
    }

    onSourceChanged: syncSource()
    onAvailableChanged: if (available) syncSource()
    onImageLoaded: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onFeatherChanged: requestPaint()
    onPaint: paintFrame(getContext("2d"))

    // Ridisegna da zero esclusivamente la risorsa corrente pronta.
    function paintFrame(ctx) {
        ctx.reset();
        ctx.clearRect(0, 0, width, height);
        if (loadedUrl === "" || loadedUrl !== String(source) ||
            !isImageLoaded(loadedUrl) || String(dimensions.source) !== loadedUrl || dimensions.status !== Image.Ready ||
            width <= 0 || height <= 0 ||
            dimensions.sourceSize.width <= 0 || dimensions.sourceSize.height <= 0) return;

        var scale = Math.max(width / dimensions.sourceSize.width, height / dimensions.sourceSize.height);
        var w = dimensions.sourceSize.width * scale;
        var h = dimensions.sourceSize.height * scale;
        // Solo l'artwork entra nella maschera; le scanline sono un Image autonomo.
        ctx.globalCompositeOperation = "source-over";
        ctx.globalAlpha = imageOpacity;
        ctx.drawImage(loadedUrl, (width - w) / 2, (height - h) / 2, w, h);
        ctx.globalAlpha = 1;
        ctx.globalCompositeOperation = "destination-in";
        var horizontal = ctx.createLinearGradient(0, 0, width, 0);
        horizontal.addColorStop(0, "transparent");
        horizontal.addColorStop(feather, "#ffffff");
        horizontal.addColorStop(1 - feather, "#ffffff");
        horizontal.addColorStop(1, "transparent");
        ctx.fillStyle = horizontal;
        ctx.fillRect(0, 0, width, height);
        var vertical = ctx.createLinearGradient(0, 0, 0, height);
        vertical.addColorStop(0, "transparent");
        vertical.addColorStop(feather, "#ffffff");
        vertical.addColorStop(1 - feather, "#ffffff");
        vertical.addColorStop(1, "transparent");
        ctx.fillStyle = vertical;
        ctx.fillRect(0, 0, width, height);
        ctx.globalCompositeOperation = "source-over";
    }
}
