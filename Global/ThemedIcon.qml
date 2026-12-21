// bartopOS — tinta per icone monocromatiche, GPL-3.0-or-later.
import QtQuick 2.8
import QtGraphicalEffects 1.0

Image {
    id: glyph
    property url iconSource: ""
    property color tintColor: theme.text
    property bool tintEnabled: true
    readonly property bool accelerated: GraphicsInfo.api === GraphicsInfo.OpenGL
    readonly property bool darkTint: tintColor.r + tintColor.g + tintColor.b < 1.5

    // In OpenGL tinta esatta tramite alpha; nel renderer software si usa
    // una sola variante scura condivisa tra tutte le palette.
    source: !tintEnabled || accelerated || !darkTint || String(iconSource) === "" ?
        iconSource : String(iconSource).replace(/\.(png|svg)$/i, "-dark.$1")
    fillMode: Image.PreserveAspectFit
    asynchronous: true
    layer.enabled: visible && tintEnabled && accelerated && status === Image.Ready
    layer.effect: ColorOverlay { color: glyph.tintColor }
}
