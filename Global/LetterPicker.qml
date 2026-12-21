// bartopOS — scelta alfabetica del modello filtrato, Qt Quick 2.7.
import QtQuick 2.7

FocusScope {
    id: picker
    property var groups: ({})
    property bool opened: false
    property int cursor: 0
    readonly property string alphabet: "#ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    signal chosen(int gameIndex, string letter)
    signal dismissed()
    visible: opened
    enabled: opened
    height: panel.height
    z: 50

    function openGroups(available) {
        groups = available;
        opened = true;
        cursor = 0;
        for (var i = 0; i < alphabet.length; i++) {
            if (groups.hasOwnProperty(alphabet.charAt(i))) { cursor = i; break; }
        }
        forceActiveFocus();
    }

    function closePicker() {
        if (!opened) return;
        opened = false;
        dismissed();
    }

    function selectLetter(index) {
        var letter = alphabet.charAt(index);
        if (!groups.hasOwnProperty(letter)) return;
        var gameIndex = groups[letter];
        closePicker();
        chosen(gameIndex, letter);
    }

    function step(direction) {
        for (var i = 1; i <= alphabet.length; i++) {
            var next = (cursor + direction + (i - 1) * (direction > 0 ? 1 : -1) + 2 * alphabet.length) % alphabet.length;
            if (groups.hasOwnProperty(alphabet.charAt(next))) { cursor = next; return; }
        }
    }

    Rectangle {
        id: panel
        width: parent.width
        height: vpx(132)
        radius: vpx(10)
        color: theme.main
        border.color: theme.text
        border.width: Math.max(1, vpx(1))

        PointerTarget { priority: 99; wheelable: true }

        Grid {
            anchors.fill: parent
            anchors.margins: vpx(9)
            columns: 9
            spacing: vpx(4)
            Repeater {
                model: picker.alphabet.length
                Rectangle {
                    width: Math.max(1, (panel.width - vpx(18) - vpx(32)) / 9)
                    height: vpx(34)
                    radius: vpx(4)
                    property string letter: picker.alphabet.charAt(index)
                    property bool available: picker.groups.hasOwnProperty(letter)
                    color: picker.cursor === index && available ? theme.accent : theme.secondary
                    opacity: available ? 1 : 0.3
                    Text {
                        anchors.centerIn: parent
                        text: parent.letter
                        font.family: subtitleFont.name
                        font.pixelSize: vpx(18)
                        font.bold: true
                        color: picker.cursor === index && parent.available ? theme.accentText : theme.text
                    }
                    PointerTarget {
                        priority: 100
                        hoverable: true
                        clickable: true
                        onPointed: if (parent.available) picker.cursor = index
                        onClicked: picker.selectLetter(index)
                    }
                }
            }
        }
    }

    ListModel {
        id: pickerHelp
        ListElement { name: "Back"; button: "cancel" }
        ListElement { name: "Select letter"; button: "accept" }
    }
    onActiveFocusChanged: if (activeFocus && opened) currentHelpbarModel = pickerHelp

    Keys.onLeftPressed: { noteKeyboardInput(); step(-1); }
    Keys.onRightPressed: { noteKeyboardInput(); step(1); }
    Keys.onUpPressed: { noteKeyboardInput(); step(-9); }
    Keys.onDownPressed: { noteKeyboardInput(); step(9); }
    Keys.onPressed: {
        noteKeyboardInput();
        if (api.keys.isCancel(event)) {
            event.accepted = true;
            if (!event.isAutoRepeat) closePicker();
        } else if (api.keys.isAccept(event)) {
            event.accepted = true;
            if (!event.isAutoRepeat) selectLetter(cursor);
        }
    }
}
