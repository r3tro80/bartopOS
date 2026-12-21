// bartopOS — filtri e ordinamento condivisi, GPL-3.0-or-later.
import QtQuick 2.7

FocusScope {
    id: controls

    signal sortChanged()
    signal contentRequested()
    signal platformRequested()
    signal letterChosen(int gameIndex, string letter)
    property var requestLetterGroups
    readonly property bool lettersAvailable: sortByIndex === 0
    readonly property int backIndex: lettersAvailable ? 7 : 6
    readonly property bool letterOpen: letterPicker.opened
    onLettersAvailableChanged: {
        if (!lettersAvailable && letterPicker && letterPicker.opened) letterPicker.closePicker();
        if (cursor > backIndex) cursor = backIndex;
    }
    function closeLetterPicker() { letterPicker.closePicker(); }
    property int cursor: 0
    readonly property real gap: vpx(4)
    readonly property real filterWidth: vpx(100) * scaleFactor
    readonly property real sortWidth: vpx(100) * scaleFactor
    readonly property real scaleFactor: Math.min(1, Math.max(0.35,
        (width - vpx(162) - (lettersAvailable ? vpx(95) : 0)) / vpx(600)))

    // Back e SU dalla lista si fermano sempre sul filtro già applicato.
    function focusFilters() {
        cursor = showFavs ? 1 : 0;
        forceActiveFocus();
    }

    height: vpx(42)

    Row {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        spacing: controls.gap

        ThemedIcon {
            iconSource: "../assets/images/icon_filter.svg"
            width: vpx(20); height: width
            anchors.verticalCenter: parent.verticalCenter
        }

        Repeater {
            model: ["All games", "Favorites"]
            Rectangle {
                width: controls.filterWidth
                height: vpx(30)
                radius: vpx(6)
                color: (index === 1) === showFavs ? theme.accent : "transparent"
                PointerTarget {
                    priority: 10
                    onPointed: { controls.cursor = index; controls.forceActiveFocus(); }
                    onClicked: { controls.cursor = index; controls.forceActiveFocus(); controls.acceptSelection(); }
                }
                FocusOutline {
                    anchors.fill: parent
                    focused: controls.activeFocus && controls.cursor === index
                    cornerRadius: parent.radius
                }
                Text {
                    anchors.fill: parent
                    anchors.margins: vpx(3)
                    text: modelData
                    color: (index === 1) === showFavs ? theme.accentText : theme.text
                    font.family: subtitleFont.name
                    font.pixelSize: vpx(16) * Math.max(0.70, controls.scaleFactor)
                    font.bold: true
                    elide: Text.ElideRight
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }

        // Dieci pixel extra per lato, senza cambiare la distanza tra opzioni.
        Item {
            width: Math.max(1, vpx(1)) + vpx(20)
            height: vpx(24)
            anchors.verticalCenter: parent.verticalCenter
            Rectangle {
                anchors.centerIn: parent
                width: Math.max(1, vpx(1))
                height: parent.height
                color: theme.text
                opacity: 0.35
            }
        }

        ThemedIcon {
            iconSource: "../assets/images/icon_sort.svg"
            width: vpx(22); height: width
            anchors.verticalCenter: parent.verticalCenter
        }

        Repeater {
            model: ["Title", "Genre", "Publisher", "Rating"]
            Rectangle {
                width: controls.sortWidth
                height: vpx(30)
                radius: vpx(6)
                color: index === sortByIndex ? theme.accent : "transparent"
                PointerTarget {
                    priority: 10
                    onPointed: { controls.cursor = index + 2; controls.forceActiveFocus(); }
                    onClicked: { controls.cursor = index + 2; controls.forceActiveFocus(); controls.acceptSelection(); }
                }
                FocusOutline {
                    anchors.fill: parent
                    focused: controls.activeFocus && controls.cursor === index + 2
                    cornerRadius: parent.radius
                }
                Text {
                    anchors.fill: parent
                    anchors.margins: vpx(3)
                    text: modelData
                    color: index === sortByIndex ? theme.accentText : theme.text
                    font.family: subtitleFont.name
                    font.pixelSize: vpx(16) * Math.max(0.70, controls.scaleFactor)
                    font.bold: true
                    elide: Text.ElideRight
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
        // Stesso separatore e spaziatura già utilizzati prima dell'ordinamento.
        Item {
            visible: controls.lettersAvailable
            width: Math.max(1, vpx(1)) + vpx(20)
            height: vpx(24)
            anchors.verticalCenter: parent.verticalCenter
            Rectangle {
                anchors.centerIn: parent
                width: Math.max(1, vpx(1))
                height: parent.height
                color: theme.text
                opacity: 0.35
            }
        }

        Rectangle {
            id: goToLetter
            anchors.verticalCenter: parent.verticalCenter
            width: vpx(66)
            height: vpx(30)
            radius: vpx(6)
            visible: controls.lettersAvailable
            color: letterPicker.opened ? theme.accent : "transparent"

            FocusOutline {
                anchors.fill: parent
                focused: controls.activeFocus && controls.cursor === 6 && !letterPicker.opened
                cornerRadius: parent.radius
            }
            Text {
                anchors.left: parent.left
                anchors.leftMargin: vpx(5)
                anchors.verticalCenter: parent.verticalCenter
                color: letterPicker.opened ? theme.accentText : theme.text
                text: "Go to"
                font.family: subtitleFont.name
                font.pixelSize: vpx(15)
                font.bold: true
            }
            ThemedIcon {
                anchors.right: parent.right
                anchors.rightMargin: vpx(5)
                anchors.verticalCenter: parent.verticalCenter
                width: vpx(9)
                height: width
                rotation: 90
                tintColor: letterPicker.opened ? theme.accentText : theme.text
                iconSource: "../assets/images/icon_scroll_arrow.svg"
            }
            PointerTarget {
                id: letterTarget
                priority: 95
                onPointed: { if (!letterPicker.opened) { controls.cursor = 6; controls.forceActiveFocus(); } }
                onClicked: {
                    controls.cursor = 6;
                    controls.toggleLetterPicker();
                }
            }
        }
    }

    // Mouse e comandi hardware condividono la stessa apertura del selettore.
    function toggleLetterPicker() {
        if (!lettersAvailable) return;
        if (letterPicker.opened) letterPicker.closePicker();
        else if (requestLetterGroups) letterPicker.openGroups(requestLetterGroups());
    }

    // Il livello modale evita attivazioni dei giochi sotto il selettore.
    Item {
        x: -controls.x
        y: -controls.y
        width: controls.parent.width
        height: controls.parent.height
        visible: letterPicker.opened
        z: 40
        PointerTarget {
            priority: 90
            wheelable: true
            onClicked: letterPicker.closePicker()
        }
    }

    LetterPicker {
        id: letterPicker
        anchors.right: parent.right
        anchors.top: parent.bottom
        anchors.topMargin: vpx(4)
        width: Math.min(controls.width, vpx(450))
        onDismissed: {
            controls.forceActiveFocus();
            currentHelpbarModel = filterHelp;
        }
        onChosen: controls.letterChosen(gameIndex, letter)
    }

    Rectangle {
        id: filterBack
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: vpx(34)
        height: width
        radius: height / 2
        color: "transparent"

        PointerTarget {
            priority: 10
            onPointed: { controls.cursor = controls.backIndex; controls.forceActiveFocus(); }
            onClicked: { showcaseScreen(); }
        }
        FocusOutline {
            anchors.fill: parent
            focused: controls.activeFocus && controls.cursor === controls.backIndex
            cornerRadius: parent.radius
        }

        ThemedIcon {
            anchors.centerIn: parent
            width: vpx(19)
            height: width
            iconSource: "../assets/images/icon_back.svg"
        }
    }

    Keys.onLeftPressed: { noteKeyboardInput(); sfxNav.play(); cursor = (cursor + backIndex) % (backIndex + 1) }
    Keys.onRightPressed: { noteKeyboardInput(); sfxNav.play(); cursor = (cursor + 1) % (backIndex + 1) }
    Keys.onUpPressed: { noteKeyboardInput(); platformRequested() }
    Keys.onDownPressed: { noteKeyboardInput(); contentRequested() }

    // Solo la conferma applica il valore: il semplice focus non filtra.
    function acceptSelection() {
        if (cursor < 2) {
            if (showFavs !== (cursor === 1)) {
                sfxToggle.play();
                toggleFavs();
            }
        } else if (cursor < 6) {
            if (sortByIndex !== cursor - 2) {
                sfxToggle.play();
                sortByIndex = cursor - 2;
                orderBy = sortByIndex === 3 ? Qt.DescendingOrder : Qt.AscendingOrder;
                sortChanged();
            }
        } else if (cursor === 6 && lettersAvailable) toggleLetterPicker();
        else backToPlatformBar();
    }

    ListModel {
        id: filterHelp
        ListElement { name: "Back"; button: "cancel" }
        ListElement { name: "Select"; button: "accept" }
    }
    onActiveFocusChanged: if (activeFocus) currentHelpbarModel = filterHelp

    Keys.onPressed: { noteKeyboardInput();
        if (!api.keys.isAccept(event)) return;
        event.accepted = true;
        if (!event.isAutoRepeat) acceptSelection();
    }
}
