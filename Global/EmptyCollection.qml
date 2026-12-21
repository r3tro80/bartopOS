// bartopOS — stato vuoto condiviso, GPL-3.0-or-later.
import QtQuick 2.7

Item {
    id: emptyState
    property bool favoritesOnly: false
    property int sourceCount: 0

    // Nessun gioco nella collezione ha precedenza sul filtro preferiti.
    readonly property bool emptyFavorites: favoritesOnly && sourceCount > 0

    Column {
        anchors.centerIn: parent
        spacing: vpx(14)
        opacity: 0.55

        ThemedIcon {
            anchors.horizontalCenter: parent.horizontalCenter
            width: vpx(48)
            height: width
            iconSource: emptyState.emptyFavorites ?
                "../assets/images/icon_empty_heart.svg" : "../assets/images/icon_empty_gamepad.svg"
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: emptyState.emptyFavorites ? "No favorite games" : "No games available"
            color: theme.text
            font.family: subtitleFont.name
            font.pixelSize: vpx(24)
        }
    }
}
