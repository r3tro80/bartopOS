// bartopOS — Wheel dei giochi, GPL-3.0-or-later.
import QtQuick 2.8
import QtGraphicalEffects 1.0
import "../Global"
import "../Lists"
import "../utils.js" as Utils

FocusScope {
    id: root
    readonly property bool letterPickerOpen: collectionControls.letterOpen
    readonly property bool pointerTransition: letterOverlay.visible
    readonly property alias edgeScrollViewport: wheel
    readonly property bool edgeScrollAllowed: wheel.count > 0 &&
        !letterPickerOpen && !pointerTransition && !restoreGridSelection

    function edgeScrollStep(direction) {
        if (!edgeScrollAllowed) return false;
        var next = Math.max(0, Math.min(wheel.count - 1, wheel.currentIndex + direction));
        if (next === wheel.currentIndex) return false;
        pointGame(next);
        return true;
    }
    // La revisione rende reattiva la scheda anche quando cambia il modello
    // ordinato ma l'indice selezionato e il numero di giochi restano uguali.
    property int selectionRevision: 0
    readonly property var game: {
        var revision = selectionRevision;
        return games.currentGame(wheel.currentIndex);
    }
    onGameChanged: if (wheel && wheel.activeFocus && game) currentGame = game
    readonly property bool wheelOnLeft: settings.WheelPosition === "Left"
    readonly property real wheelRatio: settings.WheelSize === "Small" ? 0.32 :
        settings.WheelSize === "Large" ? 0.46 : 0.39

    ListCollectionGames { id: games }

    Connections {
        target: games.games
        ignoreUnknownSignals: true
        onLayoutChanged: root.selectionRevision++
        onModelReset: root.selectionRevision++
        onRowsInserted: root.selectionRevision++
        onRowsRemoved: root.selectionRevision++
        onRowsMoved: root.selectionRevision++
    }

    // Nessun indice fuori dal modello filtrato; il puntatore usa lo stesso focus.
    function pointGame(index) {
        if (index < 0 || index >= wheel.count) return;
        wheel.forceActiveFocus();
        wheel.currentIndex = index;
    }

    function activateGame(index) {
        var selectedGame = games.currentGame(index);
        if (!selectedGame) return;
        storedCollectionGameIndex = index;
        currentGame = selectedGame;
        sfxAccept.play();
        launchGame(selectedGame);
    }

    function toggleFavorite(index) {
        var selectedGame = games.currentGame(index);
        if (!selectedGame) return;
        sfxToggle.play();
        selectedGame.favorite = !selectedGame.favorite;
    }

    function resetCollection() {
        collectionControls.closeLetterPicker();
        restoreTimer.stop();
        restoreGridSelection = false;
        selectionRevision++;
        wheel.currentIndex = wheel.count ? 0 : -1;
        if (wheel.count) wheel.positionViewAtIndex(0, ListView.Center);
    }

    function activateContent() {
        if (!wheel.count) { collectionControls.focusFilters(); return; }
        if (wheel.currentIndex < 0) wheel.currentIndex = 0;
        wheel.forceActiveFocus();
        if (restoreGridSelection) restoreTimer.restart();
    }

    // Ripristina l'identita del gioco anche dopo cambi di filtro o ordinamento.
    function restoreWheelSelection() {
        if (!restoreGridSelection || !wheel.count) return;
        restoreGridSelection = false;
        var fallback = Math.max(0, Math.min(storedCollectionGameIndex, wheel.count - 1));
        var lookup = function(i) { return games.currentGame(i); };
        var index = Utils.findGameIndex(wheel.count, lookup, restoreGameIdentity, fallback);
        if (index < 0 && restoreFallbackIdentity)
            index = Utils.findGameIndex(wheel.count, lookup, restoreFallbackIdentity, fallback);
        restoreFallbackIdentity = "";
        wheel.currentIndex = index >= 0 ? index : fallback;
        storedCollectionGameIndex = wheel.currentIndex;
        wheel.forceLayout();
        wheel.positionViewAtIndex(wheel.currentIndex, ListView.Center);
    }

    Timer {
        id: restoreTimer
        interval: 200
        repeat: false
        onTriggered: root.restoreWheelSelection()
    }

    function letterTitles() {
        var titles = [];
        for (var i = 0; i < wheel.count; i++) {
            var item = games.currentGame(i);
            titles.push(item ? item.title : "");
        }
        return titles;
    }

    function goToLetter(index, letter) {
        if (sortByIndex !== 0 || index < 0 || index >= wheel.count) return;
        pointGame(index);
        wheel.positionViewAtIndex(index, ListView.Center);
        letterOverlay.showLetter(letter);
        sfxToggle.play();
    }

    function navigateLetter(direction) {
        if (sortByIndex !== 0 || !wheel.count) return;
        var titles = letterTitles();
        var index = Utils.nextGroupIndex(titles, wheel.currentIndex, direction);
        if (index >= 0) goToLetter(index, Utils.titleGroup(titles[index]).toUpperCase());
    }

    function refreshHelp() {
        if (wheel.activeFocus && !letterPickerOpen)
            currentHelpbarModel = sortByIndex === 0 ? letterHelp : wheelHelp;
    }

    LetterOverlay { id: letterOverlay }

    // Sfondo a pagina intera: nessun bordo di clipping sopra la guida.
    // Scanline e raccordi sono livelli separati, dietro filtri, loghi e media.
    WheelBackground {
        id: wheelBackdrop
        anchors.fill: parent
        source: Utils.detailBackground(root.game, settings.WheelBackground)
    }
    ScanlineOverlay {
        visible: wheelBackdrop.hasBackground && settings.WheelShowScanlines === "Yes"
    }
    BackgroundTopFade { visible: wheelBackdrop.hasBackground }
    HelpFade { visible: wheelBackdrop.hasBackground && helpMargin > 0 }

    CollectionControls {
        id: collectionControls
        z: letterOpen ? 50 : 5
        anchors { top: parent.top; left: parent.left; right: parent.right
                  leftMargin: globalMargin; rightMargin: globalMargin }
        requestLetterGroups: function() { return Utils.letterGroups(root.letterTitles()); }
        onLetterChosen: root.goToLetter(gameIndex, letter)
        onPlatformRequested: focusPlatformBar()
        onContentRequested: root.activateContent()
        onSortChanged: {
            root.selectionRevision++;
            wheel.currentIndex = wheel.count ? 0 : -1;
            root.refreshHelp();
        }
    }

    Item {
        id: content
        anchors { top: collectionControls.bottom; topMargin: vpx(8)
                  left: parent.left; right: parent.right
                  leftMargin: globalMargin; rightMargin: globalMargin
                  bottom: parent.bottom; bottomMargin: helpMargin + vpx(8) }
        clip: true

        // Testo e media si dispongono in colonna; la scheda non prende il focus.
        Item {
            id: info
            width: Math.max(0, content.width - wheel.width - vpx(24))
            height: parent.height
            x: root.wheelOnLeft ? wheel.width + vpx(24) : 0
            visible: !!root.game
            clip: true

            // Il titolo non segue le proporzioni dei media né la lunghezza del testo.
            readonly property real titleY: height * 0.48
            readonly property bool mediaRunning: wheel.activeFocus && !root.letterPickerOpen &&
                !launchActive && Qt.application.state === Qt.ApplicationActive

            Loader {
                id: mediaFrame
                active: settings.WheelShowMedia === "Yes"
                readonly property bool hasMedia: !!item && item.hasMedia
                anchors.horizontalCenter: parent.horizontalCenter
                y: vpx(4)
                width: Math.max(0, info.width - vpx(8))
                height: hasMedia ? Math.max(0, info.titleY - y - vpx(12)) : 0
                sourceComponent: WheelMediaSequence {
                    game: root.game
                    running: info.mediaRunning
                }
            }

            FavoriteTitle {
                id: gameHeading
                y: info.titleY
                width: parent.width
                gameData: root.game
                font.pixelSize: vpx(32)
                wrapMode: Text.WordWrap
                maximumLineCount: 2
            }

            Text {
                id: gameMetadata
                anchors.top: gameHeading.bottom
                anchors.topMargin: vpx(5)
                width: parent.width
                text: Utils.wheelMetadata(root.game)
                visible: text !== ""
                color: theme.accent
                font.family: subtitleFont.name
                font.pixelSize: vpx(17)
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }

            WheelDescription {
                y: (gameMetadata.visible ? gameMetadata.y + gameMetadata.height :
                    gameHeading.y + gameHeading.height) + vpx(8)
                height: Math.max(0, parent.height - y)
                width: parent.width
                game: root.game
                visible: settings.WheelShowDescription === "Yes" && text !== ""
                running: info.mediaRunning && visible
            }

        }

        ListView {
            id: wheel
            interactive: false
            keyNavigationEnabled: true

            x: root.wheelOnLeft ? 0 : content.width - width
            width: content.width * root.wheelRatio
            height: content.height
            clip: true
            focus: true
            model: games.games
            keyNavigationWraps: false
            // Righe logiche uniformi per ListView; geometria visiva indipendente.
            readonly property real rowHeight: Math.max(1, height / 13)
            readonly property real centralHeight: height * (settings.WheelSize === "Small" ? 0.145 :
                settings.WheelSize === "Large" ? 0.20 : 0.173)
            // Lascia spazio al contorno più ampio senza tagliarlo al bordo.
            readonly property real logoReserve: settings.WheelHighlightType === "Logo glow" ?
                Math.max(vpx(56), 48) : vpx(24)
            preferredHighlightBegin: Math.max(0, (height - rowHeight) / 2)
            preferredHighlightEnd: preferredHighlightBegin
            highlightRangeMode: ListView.StrictlyEnforceRange
            highlightMoveDuration: 140
            cacheBuffer: Math.max(vpx(100), rowHeight * 2)

            PointerTarget {
                parent: wheel
                priority: 1
                hoverable: false
                clickable: false
                wheelable: true
                onScrolled: if (wheel.count) root.pointGame(Math.max(0,
                    Math.min(wheel.count - 1, wheel.currentIndex + direction)))
            }

            Component.onCompleted: {
                currentIndex = count ? Math.max(0, Math.min(storedCollectionGameIndex, count - 1)) : -1;
                if (currentIndex >= 0) positionViewAtIndex(currentIndex, ListView.Center);
            }
            onCountChanged: {
                root.selectionRevision++;
                if (!count) {
                    currentIndex = -1;
                    if (root.activeFocus && !collectionControls.activeFocus)
                        collectionControls.focusFilters();
                } else {
                    if (currentIndex < 0) currentIndex = 0;
                    if (currentIndex >= count) currentIndex = count - 1;
                    if (restoreGridSelection) restoreTimer.restart();
                }
            }
            onCurrentIndexChanged: if (currentIndex >= 0 && activeFocus) {
                currentGameIndex = currentIndex;
                storedCollectionGameIndex = currentIndex;
                currentGame = games.currentGame(currentIndex);
            }
            onActiveFocusChanged: if (activeFocus) {
                if (currentIndex >= 0) {
                    currentGame = games.currentGame(currentIndex);
                    storedCollectionGameIndex = currentIndex;
                }
                root.refreshHelp();
            }

            delegate: Item {
                id: row
                width: wheel.width
                height: wheel.rowHeight
                property var gameData: modelData
                readonly property bool selected: ListView.isCurrentItem
                // Usa la posizione animata della ListView, non un salto per indice:
                // i loghi cambiano scala, posizione e opacità durante lo scorrimento.
                readonly property real visualDistance: (row.y + row.height / 2 -
                    wheel.contentY - wheel.height / 2) / wheel.rowHeight
                readonly property real arcPosition: Utils.wheelArcPosition(visualDistance)
                readonly property real logoScale: Utils.wheelLogoScale(visualDistance)
                readonly property real logoHeight: wheel.centralHeight * logoScale
                readonly property real logoOpacity: Utils.wheelLogoOpacity(Math.abs(index - wheel.currentIndex),
                    arcPosition, logoHeight / Math.max(1, wheel.height))
                readonly property string logoPath: Utils.wheelAssets(gameData).logo
                z: selected ? 100 : 20 - Math.abs(visualDistance)

                Item {
                    id: logoArea
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.horizontalCenterOffset: Utils.wheelLogoOffset(row.width,
                        row.logoScale, row.arcPosition, wheel.logoReserve, vpx(5), root.wheelOnLeft)
                    y: wheel.contentY + wheel.height * (0.5 + row.arcPosition) - row.y - height / 2
                    width: Math.max(1, (row.width - wheel.logoReserve) * row.logoScale)
                    height: Math.max(1, row.logoHeight)
                    opacity: row.logoOpacity

                    // Un solo effetto sul logo con focus reale. Il glow
                    // segue l'alfa; il ripiego ovale serve anche in software.
                    Item {
                        id: focusGlow
                        anchors.fill: parent
                        visible: row.selected && wheel.activeFocus && !root.letterPickerOpen
                        readonly property bool breathing: visible && settings.AnimateHighlight === "Yes"
                        readonly property bool contourReady: visible && contourLoader.status === Loader.Ready
                        property real breath: 0
                        // Unica sorgente colore per entrambi gli effetti.
                        readonly property color tint: theme.focusBorder

                        Loader {
                            id: contourLoader
                            anchors.fill: parent
                            active: focusGlow.visible && settings.WheelHighlightType === "Logo glow" &&
                                    GraphicsInfo.api === GraphicsInfo.OpenGL && logoImage.status === Image.Ready
                            sourceComponent: Glow {
                                source: logoImage
                                radius: 18
                                samples: 37
                                spread: 0.45
                                transparentBorder: true
                                cached: false
                                color: Qt.rgba(focusGlow.tint.r, focusGlow.tint.g, focusGlow.tint.b,
                                               focusGlow.tint.a * (0.98 - 0.38 * focusGlow.breath))
                            }
                        }

                        // Alone ovale vettoriale tinteggiato in modo dinamico,
                        // disponibile in OpenGL e software senza shader/asset duplicati.
                        Loader {
                            anchors.centerIn: parent
                            width: parent.width + vpx(32)
                            height: parent.height + vpx(26)
                            active: focusGlow.visible && !focusGlow.contourReady
                            opacity: 1 - 0.42 * focusGlow.breath
                            sourceComponent: Canvas {
                                id: ovalGlow
                                readonly property color tint: focusGlow.tint
                                renderTarget: Canvas.Image
                                onTintChanged: requestPaint()
                                onWidthChanged: requestPaint()
                                onHeightChanged: requestPaint()
                                onAvailableChanged: if (available) requestPaint()
                                onPaint: {
                                    var ctx = getContext("2d");
                                    ctx.reset();
                                    ctx.clearRect(0, 0, width, height);
                                    if (width <= 0 || height <= 0) return;
                                    ctx.scale(width / 2, height / 2);
                                    var gradient = ctx.createRadialGradient(1, 1, 0, 1, 1, 1);
                                    gradient.addColorStop(0, Qt.rgba(tint.r, tint.g, tint.b, tint.a * 0.85));
                                    gradient.addColorStop(0.25, Qt.rgba(tint.r, tint.g, tint.b, tint.a * 0.69));
                                    gradient.addColorStop(0.55, Qt.rgba(tint.r, tint.g, tint.b, tint.a * 0.34));
                                    gradient.addColorStop(0.80, Qt.rgba(tint.r, tint.g, tint.b, tint.a * 0.10));
                                    gradient.addColorStop(1, Qt.rgba(tint.r, tint.g, tint.b, 0));
                                    ctx.fillStyle = gradient;
                                    ctx.fillRect(0, 0, 2, 2);
                                }
                            }
                        }

                        SequentialAnimation on breath {
                            running: focusGlow.breathing
                            loops: Animation.Infinite
                            onStopped: focusGlow.breath = 0
                            NumberAnimation { from: 0; to: 1; duration: 900; easing.type: Easing.InOutSine }
                            NumberAnimation { from: 1; to: 0; duration: 900; easing.type: Easing.InOutSine }
                        }
                    }

                    Image {
                        id: logoImage
                        anchors.fill: parent
                        visible: !focusGlow.contourReady
                        source: row.logoPath
                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
                        sourceSize: Qt.size(Math.max(1, row.width - wheel.logoReserve), Math.max(1, wheel.centralHeight))
                    }

                    Text {
                        anchors.fill: parent
                        visible: logoImage.status !== Image.Ready
                        text: row.gameData ? row.gameData.title : ""
                        color: theme.text
                        font.family: titleFont.name
                        font.pixelSize: Math.max(1, Math.min(vpx(36) * row.logoScale, height * 0.65))
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        wrapMode: Text.WordWrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                    }
                }

                // Il hit-test segue la posizione effettiva dei loghi sovrapposti.
                PointerTarget {
                    parent: logoArea
                    enabled: row.logoOpacity > 0.015
                    priority: row.selected ? 19 : Math.max(10, 18 - Math.floor(Math.abs(row.visualDistance)))
                    onPointed: root.pointGame(index)
                    onClicked: { root.pointGame(index); root.activateGame(index); }
                }

            }

            Keys.onUpPressed: { noteVerticalNavigation(-1, event.isAutoRepeat); event.accepted = true;
                if (currentIndex <= 0) {
                    if (!event.isAutoRepeat) collectionControls.focusFilters();
                } else { decrementCurrentIndex(); sfxNav.play(); }
            }
            Keys.onDownPressed: { noteVerticalNavigation(1, event.isAutoRepeat); event.accepted = true;
                if (currentIndex < count - 1) { incrementCurrentIndex(); sfxNav.play(); }
            }
        }

        EmptyCollection {
            anchors.fill: parent
            visible: wheel.count === 0
            favoritesOnly: showFavs
            sourceCount: games.sourceCount
        }
    }

    Keys.onPressed: {
        noteKeyboardInput();
        if (api.keys.isCancel(event)) {
            event.accepted = true;
            if (event.isAutoRepeat) return;
            if (wheel.activeFocus) { sfxBack.play(); collectionControls.focusFilters(); }
            else backToPlatformBar();
        } else if (wheel.activeFocus) {
            if (api.keys.isAccept(event)) {
                event.accepted = true;
                if (!event.isAutoRepeat) root.activateGame(wheel.currentIndex);
            } else if (event.isAutoRepeat) {
                if (api.keys.isDetails(event) || api.keys.isFilters(event) ||
                    api.keys.isPageUp(event) || api.keys.isPageDown(event) ||
                    api.keys.isNextPage(event) || api.keys.isPrevPage(event)) event.accepted = true;
            } else if (api.keys.isDetails(event)) {
                event.accepted = true;
                root.toggleFavorite(wheel.currentIndex);
            } else if (api.keys.isFilters(event)) {
                event.accepted = true;
                sfxToggle.play();
                toggleFavs();
            } else if (api.keys.isPageUp(event) || api.keys.isPageDown(event)) {
                event.accepted = true;
                root.navigateLetter(api.keys.isPageDown(event) ? 1 : -1);
            } else if (api.keys.isNextPage(event) || api.keys.isPrevPage(event)) {
                event.accepted = true;
                if (!api.collections.count) return;
                var direction = api.keys.isNextPage(event) ? 1 : -1;
                currentCollectionIndex = (currentCollectionIndex + direction + api.collections.count) % api.collections.count;
                sfxToggle.play();
            }
        }
    }

    ListModel {
        id: wheelHelp
        ListElement { name: "Back"; button: "cancel" }
        ListElement { name: "Toggle favorite"; button: "details" }
        ListElement { name: "Filters"; button: "filters" }
        ListElement { name: "Launch"; button: "accept" }
    }
    ListModel {
        id: letterHelp
        ListElement { name: "Back"; button: "cancel" }
        ListElement { name: "Toggle favorite"; button: "details" }
        ListElement { name: "Filters"; button: "filters" }
        ListElement { name: "Launch"; button: "accept" }
        ListElement { name: "Previous letter"; button: "pageUp" }
        ListElement { name: "Next letter"; button: "pageDown" }
    }
    onActiveFocusChanged: if (activeFocus) refreshHelp()
}
