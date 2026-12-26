// gameOS theme
// Copyright (C) 2018-2020 Seth Powell
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program. If not, see <http://www.gnu.org/licenses/>.

import QtQuick 2.7
import "../utils.js" as Utils

FocusScope {
    id: bar

    property bool compact: false
    property bool homeActive: true
    property bool settingsActive: false
    property bool detailsActive: false
    property bool galleryActive: false
    onGalleryActiveChanged: refreshHelp()
    onDetailsActiveChanged: refreshHelp()
    property int cursor: -1
    readonly property int platformCount: api.collections.count
    // L'area del delegate include il respiro del bordo, anche ai limiti della lista.
    readonly property real focusGutter: vpx(4)
    readonly property real tileSpacing: vpx(10)
    // Il fattore Home determina il numero di posti interi, non un taglio del sesto logo.
    property real homeTileScale: 1.25
    // Gli indicatori si ridimensionano con la barra, senza diventare selezionabili.
    readonly property real scrollArrowWidth: compact ? vpx(12) : vpx(17)
    readonly property real scrollArrowHeight: compact ? vpx(16) : vpx(22)
    readonly property int visibleSlots: slotCountForWidth(platforms.width, compact)
    property int firstVisibleIndex: 0
    // Scorre per posti interi quando cambia il sistema di una scheda.
    // Nessun logo parziale: firstVisibleIndex rimane un intero.
    Behavior on firstVisibleIndex {
        enabled: !bar.activeFocus && bar.compact && !systemScroll.dragging
        NumberAnimation { duration: 180; easing.type: Easing.InOutQuad }
    }
    readonly property int visiblePlatformCount: Math.max(0, Math.min(visibleSlots, platformCount - firstVisibleIndex))
    readonly property real tileWidth: tileWidthForSlots(platforms.width, visibleSlots)
    property real tileHeight: Math.max(vpx(36), tileWidth * Number(settings.WideRatio) * (compact ? 0.55 : 1))

    signal platformAccepted(int index)
    signal homeAccepted()
    signal homePointerAccepted()
    signal backRequested()
    signal settingsAccepted()
    signal contentRequested()

    // Riserva spazio soltanto se il mouse è abilitato e ci sono loghi fuori vista.
    readonly property real scrollSpace: settings.EnableMouse === "Yes" &&
        visibleSlots > 0 && platformCount > visibleSlots ? vpx(18) : 0
    property real stripHeight: tileHeight + vpx(24)
    Behavior on stripHeight { NumberAnimation { duration: 140 } }
    height: stripHeight + scrollSpace

    // Il cursore di navigazione è distinto dal sistema aperto.
    function focusCurrent() {
        cursor = settingsActive ? platformCount : homeActive || !platformCount ? -1 : displayedCollectionIndex;
        forceActiveFocus();
        revealCursor();
    }

    // Calcola un numero intero di schede e ripartisce lo spazio residuo.
    function slotCountForWidth(width, isCompact) {
        if (width <= 2 * focusGutter) return 0;
        var preferred = isCompact ? 7 : Math.max(1, Math.floor(7 / Math.max(1, homeTileScale)));
        var minWidth = isCompact ? vpx(80) : vpx(100);
        var fitting = Math.floor((width - 2 * focusGutter + tileSpacing) / (minWidth + tileSpacing));
        return Math.max(1, Math.min(preferred, fitting));
    }

    function tileWidthForSlots(width, slots) {
        if (slots <= 0) return 0;
        // Arrotonda per difetto per non superare mai il bordo della viewport.
        return Math.max(0, Math.floor((width - 2 * focusGutter - (slots - 1) * tileSpacing) / slots));
    }

    // Sposta la finestra solo di indici interi, mantenendo visibile il cursore.
    function revealCursor() {
        var maxStart = Math.max(0, platformCount - visibleSlots);
        if (visibleSlots <= 0 || platformCount <= 0) {
            firstVisibleIndex = 0;
            return;
        }

        var start = Math.max(0, Math.min(firstVisibleIndex, maxStart));
        if (cursor >= 0 && cursor < platformCount) {
            if (cursor < start) start = cursor;
            else if (cursor >= start + visibleSlots) start = cursor - visibleSlots + 1;
        }
        firstVisibleIndex = Math.max(0, Math.min(start, maxStart));
    }

    // Muove solo la finestra dei loghi; non cambia la piattaforma aperta.
    // Se il focus è già sui sistemi, lo mantiene visibile durante il drag.
    function scrollWindow(position) {
        if (visibleSlots <= 0 || platformCount <= 0) return;
        firstVisibleIndex = Math.max(0, Math.min(platformCount - visibleSlots, Math.round(position)));
        if (activeFocus && cursor >= 0 && cursor < platformCount)
            cursor = Math.max(firstVisibleIndex, Math.min(cursor, firstVisibleIndex + visibleSlots - 1));
    }

    onVisibleSlotsChanged: revealCursor()
    onCursorChanged: { revealCursor(); refreshHelp(); }
    onPlatformCountChanged: {
        cursor = Math.max(-1, Math.min(cursor, platformCount));
        revealCursor();
    }
    onHomeActiveChanged: {
        if (!activeFocus && !settingsActive) cursor = homeActive ? -1 : displayedCollectionIndex;
        refreshHelp();
    }
    onSettingsActiveChanged: {
        if (!activeFocus && settingsActive) cursor = platformCount;
        refreshHelp();
    }
    property int openedIndex: displayedCollectionIndex
    onOpenedIndexChanged: {
        if (!homeActive && !settingsActive && !activeFocus && openedIndex >= 0) cursor = openedIndex;
        revealCursor();
    }
    Component.onCompleted: revealCursor()

    Rectangle {
        id: homeButton
        PointerTarget {
            priority: 30
            onPointed: { bar.cursor = -1; bar.forceActiveFocus(); }
            onClicked: { bar.homePointerAccepted(); }
        }
        anchors.left: parent.left
        anchors.leftMargin: globalMargin
        anchors.verticalCenter: platforms.verticalCenter
        width: vpx(42)
        height: width
        radius: width / 2
        antialiasing: true
        color: bar.homeActive ? theme.accent : "transparent"
        FocusOutline {
            anchors.fill: parent
            focused: bar.activeFocus && bar.cursor === -1
            cornerRadius: parent.width / 2
        }

        ThemedIcon {
            anchors.centerIn: parent
            width: vpx(23)
            height: width
            tintColor: bar.homeActive ? theme.accentText : theme.text
            iconSource: "../assets/images/icon_home.svg"
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            opacity: bar.homeActive || (bar.activeFocus && bar.cursor === -1) ? 1 : 0.55
        }
    }

    // La freccia occupa sempre il proprio spazio: la visibilità segue il
    // limite effettivo della lista, non l'indice dell'elemento selezionato.
    ThemedIcon {
        id: leftScrollArrow
        PointerTarget {
            priority: 30
            hoverable: false
            onClicked: { bar.cursor = Math.max(0, bar.firstVisibleIndex - 1); bar.forceActiveFocus(); }
        }
        anchors.left: homeButton.right
        anchors.leftMargin: vpx(4)
        anchors.verticalCenter: platforms.verticalCenter
        width: bar.scrollArrowWidth
        height: bar.scrollArrowHeight
        iconSource: "../assets/images/icon_scroll_arrow.svg"
        fillMode: Image.PreserveAspectFit
        asynchronous: true
        mirror: true
        opacity: 0.65
        visible: bar.visiblePlatformCount > 0 && bar.firstVisibleIndex > 0
    }

    ThemedIcon {
        id: rightScrollArrow
        PointerTarget {
            priority: 30
            hoverable: false
            onClicked: { bar.cursor = Math.min(bar.platformCount - 1, bar.firstVisibleIndex + bar.visiblePlatformCount); bar.forceActiveFocus(); }
        }
        anchors.right: settingsButton.left
        anchors.rightMargin: vpx(4)
        anchors.verticalCenter: platforms.verticalCenter
        width: bar.scrollArrowWidth
        height: bar.scrollArrowHeight
        iconSource: "../assets/images/icon_scroll_arrow.svg"
        fillMode: Image.PreserveAspectFit
        asynchronous: true
        opacity: 0.65
        visible: bar.visiblePlatformCount > 0 && bar.firstVisibleIndex + bar.visiblePlatformCount < bar.platformCount
    }

    // Finestra di sistemi interi: nessun delegate parziale ai lati, anche
    // durante lo scorrimento o il passaggio dalla Home alla barra compatta.
    Item {
        id: platforms

        anchors.left: leftScrollArrow.right
        anchors.leftMargin: vpx(4)
        anchors.right: rightScrollArrow.left
        anchors.rightMargin: vpx(4)
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.bottomMargin: bar.scrollSpace
        clip: true

        Row {
            anchors.fill: parent
            spacing: Math.max(0, bar.tileSpacing - 2 * bar.focusGutter)

            Repeater {
                model: bar.visiblePlatformCount
                Item {
                    width: bar.tileWidth + 2 * bar.focusGutter
                    height: platforms.height
                    readonly property int collectionIndex: bar.firstVisibleIndex + index
                    readonly property var collectionData: collectionIndex >= 0 && collectionIndex < bar.platformCount ? api.collections.get(collectionIndex) : null
                    property bool opened: !bar.homeActive && !bar.settingsActive && collectionIndex === displayedCollectionIndex
                    property bool highlighted: bar.activeFocus && collectionIndex === bar.cursor
                    property string platformFilename: collectionData ? Utils.processPlatformName(collectionData.shortName) : ""
                    PointerTarget {
                        priority: 30
                        onPointed: { bar.cursor = collectionIndex; bar.forceActiveFocus(); }
                        onClicked: { bar.platformAccepted(collectionIndex); }
                    }

                    Rectangle {
                        anchors.centerIn: parent
                        width: bar.tileWidth
                        // Usa l'altezza disponibile anche durante la transizione della barra.
                        height: Math.min(bar.tileHeight, Math.max(0, platforms.height - vpx(24)))
                        radius: vpx(12)
                        antialiasing: true
                        color: opened ? theme.accent : "transparent"
                        border.width: 0

                        FocusOutline {
                            anchors.fill: parent
                            focused: highlighted
                            cornerRadius: parent.radius
                            z: 2
                        }

                        ThemedIcon {
                            id: collectionlogo
                            anchors.fill: parent
                            anchors.margins: bar.compact ? vpx(7) : vpx(12)
                            tintColor: opened ? theme.accentText : theme.text
                            tintEnabled: true
                            iconSource: platformFilename ? "../assets/images/logospng/" + platformFilename + ".png" : ""
                            sourceSize: Qt.size(Math.max(1, width), Math.max(1, height))
                            fillMode: Image.PreserveAspectFit
                            asynchronous: true
                            smooth: true
                            opacity: opened || highlighted ? 1 : 0.45
                        }

                        Text {
                            anchors.fill: parent
                            anchors.margins: vpx(5)
                            text: collectionData ? collectionData.name : ""
                            color: opened ? theme.accentText : theme.text
                            font.family: subtitleFont.name
                            font.pixelSize: bar.compact ? vpx(13) : vpx(18)
                            font.bold: true
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            elide: Text.ElideRight
                            wrapMode: Text.WordWrap
                            visible: collectionlogo.status === Image.Error || collectionlogo.status === Image.Null
                            opacity: opened || highlighted ? 1 : 0.55
                        }
                    }
                }
            }
        }
    }

    // La barra segue la larghezza dei soli loghi, lasciando Home e Settings fissi.
    PointerScrollBar {
        id: systemScroll
        anchors.left: platforms.left
        anchors.right: platforms.right
        anchors.top: platforms.bottom
        height: bar.scrollSpace
        horizontal: true
        discrete: true
        discreteExtent: bar.platformCount
        discreteViewport: bar.visibleSlots
        discretePosition: bar.firstVisibleIndex
        onPositionRequested: bar.scrollWindow(position)
    }

    Rectangle {
        id: settingsButton
        PointerTarget {
            priority: 30
            onPointed: { bar.cursor = bar.platformCount; bar.forceActiveFocus(); }
            onClicked: { bar.settingsAccepted(); }
        }
        anchors.right: parent.right
        anchors.rightMargin: globalMargin
        anchors.verticalCenter: platforms.verticalCenter
        width: vpx(42)
        height: width
        radius: width / 2
        antialiasing: true
        color: bar.settingsActive ? theme.accent : "transparent"

        FocusOutline {
            anchors.fill: parent
            focused: bar.activeFocus && bar.cursor === bar.platformCount
            cornerRadius: parent.width / 2
            z: 2
        }

        ThemedIcon {
            anchors.centerIn: parent
            width: vpx(24)
            height: width
            tintColor: bar.settingsActive ? theme.accentText : theme.text
            iconSource: "../assets/images/settingsicon.svg"
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            opacity: bar.settingsActive || (bar.activeFocus && bar.cursor === bar.platformCount) ? 1 : 0.55
        }
    }

    PointerTarget {
        priority: 30
        hoverable: false
        clickable: false
        wheelable: true
        onScrolled: { bar.forceActiveFocus(); bar.moveCursor(direction); }
    }
    // Home e Settings sono estremi definitivi, senza scorrimento circolare.
    function moveCursor(direction) {
        var next = Math.max(-1, Math.min(platformCount, cursor + direction));
        if (next === cursor) return;
        cursor = next;
        sfxNav.play();
    }

    Keys.onLeftPressed: { noteKeyboardInput(); moveCursor(-1) }
    Keys.onRightPressed: { noteKeyboardInput(); moveCursor(1) }
    Keys.onDownPressed: { noteKeyboardInput(); contentRequested() }
    Keys.onPressed: { noteKeyboardInput();
        if (api.keys.isAccept(event)) {
            event.accepted = true;
            if (event.isAutoRepeat) return;
            if (cursor === -1) homeAccepted();
            else if (cursor === platformCount) settingsAccepted();
            else if (cursor >= 0 && cursor < platformCount) platformAccepted(cursor);
        } else if (api.keys.isCancel(event)) {
            // Non consumare Back sull'icona Home: apre il menu nativo Pegasus.
            if (homeActive && cursor === -1) {
                event.accepted = event.isAutoRepeat;
                return;
            }
            event.accepted = true;
            if (!event.isAutoRepeat) backRequested();
        } else if (api.keys.isFilters(event) && !event.isAutoRepeat) {
            event.accepted = true;
            settingsAccepted();
        }
    }

    ListModel {
        id: settingsPlatformHelp
        ListElement { name: "Home"; button: "cancel" }
        ListElement { name: "Select"; button: "accept" }
    }
    ListModel {
        id: platformHomeHelp
        ListElement { name: "Home"; button: "cancel" }
        ListElement { name: "Settings"; button: "filters" }
        ListElement { name: "Select"; button: "accept" }
    }
    // Sulla Home già aperta la conferma non ha una nuova azione.
    ListModel {
        id: nativeMenuHelp
        ListElement { name: "Menu"; button: "cancel" }
        ListElement { name: "Settings"; button: "filters" }
    }
    ListModel {
        id: detailsPlatformHelp
        ListElement { name: "Back"; button: "cancel" }
        ListElement { name: "Select"; button: "accept" }
        ListElement { name: "Settings"; button: "filters" }
    }
    function refreshHelp() {
        if (!activeFocus) return;
        currentHelpbarModel = homeActive && cursor === -1 ? nativeMenuHelp :
            detailsActive || galleryActive ? detailsPlatformHelp :
            settingsActive && cursor === platformCount ? settingsPlatformHelp : platformHomeHelp;
    }
    onActiveFocusChanged: {
        if (!activeFocus && !homeActive && !settingsActive && openedIndex >= 0)
            cursor = openedIndex;
        refreshHelp();
    }
}
