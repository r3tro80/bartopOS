// bartopOS — cinque cursori originali, GPL-3.0-or-later.
import QtQuick 2.7

Canvas {
    id: cursor
    property string pointerStyle: "Arrow"
    // Il punto attivo coincide con il centro del mirino o con la punta del guanto.
    readonly property real hotspotX: pointerStyle === "Lightgun" ? width / 2 :
        pointerStyle === "Cartoon" ? width * 12.625 / 32 : 0
    readonly property real hotspotY: pointerStyle === "Lightgun" ? height / 2 :
        pointerStyle === "Cartoon" ? height / 32 : 0
    width: pointerStyle === "Pixel" ? Math.max(16, Math.round(vpx(32) / 16) * 16) : vpx(32)
    height: width
    smooth: false
    onPointerStyleChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onVisibleChanged: if (visible) requestPaint()

    onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        ctx.clearRect(0, 0, width, height);
        if (pointerStyle === "Pixel") {
            // E1: griglia originale, senza interpolazione fra i pixel.
            var rows = ["B","BB","BWB","BWWB","BWWWB","BWWWWB","BWWWWWB",
                "BWWWWWWB","BWWWWWWWB","BWWWWWWWWB","BWWWWWBBBB","BWWBWWB",
                "BWBBWWB","BB..BWWB","B...BWWB",".....BB"];
            var unit = width / 16;
            for (var y = 0; y < rows.length; y++)
                for (var x = 0; x < rows[y].length; x++) {
                    if (rows[y][x] === ".") continue;
                    ctx.fillStyle = rows[y][x] === "B" ? "#101010" : "#ffffff";
                    ctx.fillRect(x * unit, y * unit, unit, unit);
                }
            return;
        }
        ctx.scale(width / 32, height / 32);
        ctx.lineJoin = "round";
        ctx.lineCap = "round";
        if (pointerStyle === "Lightgun") {
            // Lightgun A: anello grande e quattro tacche che lo attraversano.
            ctx.beginPath();
            ctx.moveTo(16, 2); ctx.lineTo(16, 11);
            ctx.moveTo(16, 21); ctx.lineTo(16, 30);
            ctx.moveTo(2, 16); ctx.lineTo(11, 16);
            ctx.moveTo(21, 16); ctx.lineTo(30, 16);
            ctx.moveTo(26, 16); ctx.arc(16, 16, 10, 0, 2 * Math.PI);
            ctx.strokeStyle = "#101010"; ctx.lineWidth = 3.5; ctx.stroke();
            ctx.strokeStyle = "#ffffff"; ctx.lineWidth = 1.8; ctx.stroke();
            return;
        }
        if (pointerStyle === "Cartoon") {
            // Guanto retrò originale, con indice e polsino. Coordinate proporzionali.
            ctx.translate(1, 1);
            ctx.scale(0.75, 0.75);
            ctx.beginPath();
            ctx.moveTo(11, 30);
            ctx.bezierCurveTo(9, 27, 5, 23, 3, 19);
            ctx.bezierCurveTo(1, 15, 5, 13, 8, 16);
            ctx.lineTo(12, 20); ctx.lineTo(12, 5);
            ctx.bezierCurveTo(12, -1, 19, -1, 19, 5);
            ctx.lineTo(19, 15);
            ctx.bezierCurveTo(19, 10, 25, 10, 25, 15);
            ctx.lineTo(25, 17);
            ctx.bezierCurveTo(26, 13, 31, 14, 31, 19);
            ctx.lineTo(31, 20);
            ctx.bezierCurveTo(34, 17, 38, 20, 37, 25);
            ctx.quadraticCurveTo(36, 32, 30, 35);
            ctx.lineTo(14, 35); ctx.closePath();
            ctx.fillStyle = "#ffffff"; ctx.fill();
            ctx.strokeStyle = "#101010"; ctx.lineWidth = 1.7; ctx.stroke();
            ctx.beginPath();
            ctx.moveTo(13, 30); ctx.quadraticCurveTo(18, 28, 21, 24);
            ctx.moveTo(19, 15); ctx.lineTo(19, 19);
            ctx.moveTo(25, 17); ctx.lineTo(25, 21);
            ctx.moveTo(31, 20); ctx.lineTo(31, 23);
            ctx.lineWidth = 1.3; ctx.stroke();
            ctx.beginPath();
            ctx.moveTo(14, 33); ctx.lineTo(30, 33);
            ctx.quadraticCurveTo(32, 33, 32, 35);
            ctx.lineTo(32, 37); ctx.quadraticCurveTo(32, 39, 30, 39);
            ctx.lineTo(14, 39); ctx.quadraticCurveTo(12, 39, 12, 37);
            ctx.lineTo(12, 35); ctx.quadraticCurveTo(12, 33, 14, 33);
            ctx.closePath(); ctx.fill();
            ctx.lineWidth = 1.7; ctx.stroke();
            return;
        }
        ctx.beginPath();
        ctx.moveTo(1, 1);
        if (pointerStyle === "Arcade") {
            ctx.lineTo(28, 12); ctx.lineTo(15, 16); ctx.lineTo(10, 29);
        } else {
            ctx.lineTo(23, 18); ctx.lineTo(14, 18); ctx.lineTo(20, 28);
            ctx.lineTo(15, 31); ctx.lineTo(9, 20); ctx.lineTo(1, 27);
        }
        ctx.closePath();
        ctx.fillStyle = "#ffffff";
        ctx.strokeStyle = "#ffffff"; ctx.lineWidth = 3; ctx.stroke();
        ctx.strokeStyle = "#101010"; ctx.lineWidth = 1.5; ctx.stroke();
        ctx.fill();
    }
}
