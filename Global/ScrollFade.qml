// bartopOS — sfumatura dei bordi di una vista verticale, GPL-3.0-or-later.
import QtQuick 2.7

Item {
    id: fade

    property var view
    property real fadeHeight: vpx(72)
    property real selectionPadding: vpx(24)
    property bool drawBottom: helpMargin === 0
    readonly property bool protectSelection: !!view && view.activeFocus && !!view.currentItem
    readonly property real itemTop: protectSelection ? view.currentItem.y - view.contentY : 0
    readonly property real itemBottom: protectSelection ?
                                          itemTop + view.currentItem.height + selectionPadding : 0

    // Il gradiente non intercetta input e non copre il gioco selezionato.
    anchors.fill: view
    z: 8

    Rectangle {
        anchors.top: parent.top
        width: parent.width
        height: Math.max(0, Math.min(fade.fadeHeight, parent.height / 2))
        visible: !!fade.view && fade.view.count > 0 && !fade.view.atYBeginning && height > 0 &&
                 (!fade.protectSelection || fade.itemTop - fade.selectionPadding >= height)
        gradient: Gradient {
            GradientStop { position: 0; color: theme.main }
            GradientStop { position: 1; color: Qt.rgba(0, 0, 0, 0) }
        }
    }

    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: Math.max(0, Math.min(fade.fadeHeight, parent.height / 2))
        visible: fade.drawBottom && !!fade.view && fade.view.count > 0 && !fade.view.atYEnd &&
                 height > 0 && (!fade.protectSelection || parent.height - fade.itemBottom >= height)
        gradient: Gradient {
            GradientStop { position: 0; color: "transparent" }
            GradientStop { position: 1; color: theme.footer }
        }
    }
}
