// bartopOS — gradiente fisso della guida comandi, GPL-3.0-or-later.
import QtQuick 2.7

Rectangle {
    id: fade
    anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
    height: helpFadeHeight
    visible: helpMargin > 0
    readonly property color footerColor: theme.footer
    gradient: Gradient {
        GradientStop { position: 0; color: Qt.rgba(fade.footerColor.r, fade.footerColor.g, fade.footerColor.b, 0) }
        GradientStop {
            position: Math.max(0, 1 - helpMargin / Math.max(1, helpFadeHeight))
            color: Qt.rgba(fade.footerColor.r, fade.footerColor.g, fade.footerColor.b, 0.95)
        }
        GradientStop { position: 1; color: fade.footerColor }
    }
}
