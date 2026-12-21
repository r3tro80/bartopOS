// bartopOS — raccordo dello sfondo con la barra dei sistemi, GPL-3.0-or-later.
import QtQuick 2.7

Rectangle {
    anchors { top: parent.top; left: parent.left; right: parent.right }
    height: Math.min(vpx(76), parent.height)
    gradient: Gradient {
        GradientStop { position: 0; color: theme.main }
        GradientStop { position: 1; color: "transparent" }
    }
}
