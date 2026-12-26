// bartopOS — indicatore preferiti proporzionato all'artwork reale, GPL-3.0-or-later.
import QtQuick 2.7

Rectangle {
    id: badge
    property var gameData
    property color favoriteColor: theme.accent
    property real artworkWidth: 0
    property real artworkHeight: 0
    readonly property real inset: Math.max(vpx(5), width * 0.25)

    // L'alfa appartiene al fondo, non al cuore. Contrasto indipendente dal tema.
    function accentLuminance(color) {
        function linear(c) { return c <= 0.04045 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4); }
        return 0.2126 * linear(color.r) + 0.7152 * linear(color.g) + 0.0722 * linear(color.b);
    }
    function badgeDiameter(w, h) {
        var shortSide = Math.max(0, Math.min(w, h));
        return Math.min(shortSide * 0.28, Math.max(vpx(20), Math.min(vpx(44), shortSide * 0.14)));
    }

    width: badgeDiameter(artworkWidth, artworkHeight)
    height: width
    radius: width / 2
    antialiasing: true
    color: accentLuminance(favoriteColor) < 0.179 ? Qt.rgba(1, 1, 1, 0.6) : Qt.rgba(0, 0, 0, 0.6)
    visible: !!gameData && gameData.favorite && width > 0
    Loader {
        anchors.centerIn: parent
        width: badge.width * 0.78
        height: width
        active: badge.visible
        sourceComponent: FavoriteHeart {
            gameData: badge.gameData
            favoriteColor: badge.favoriteColor
            interactive: false
            glyphInset: 0
        }
    }
}
