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
import "../Global"
import "../GridView"
import "../GameDetails" as Details
import "../Lists"
import "../utils.js" as Utils

FocusScope {
    id: root
    readonly property bool letterPickerOpen: collectionControls.letterOpen
    readonly property bool pointerTransition: letterOverlay.visible
    readonly property alias edgeScrollViewport: softwarelist
    readonly property bool edgeScrollAllowed: softwarelist.count > 0 && !galleryOpen &&
        !letterPickerOpen && !pointerTransition && !restoreGridSelection

    function edgeScrollStep(direction) {
        if (!edgeScrollAllowed) return false;
        var next = Math.max(0, Math.min(softwarelist.count - 1, softwarelist.currentIndex + direction));
        if (next === softwarelist.currentIndex) return false;
        gameLocked = false;
        softwarelist.forceActiveFocus();
        softwarelist.currentIndex = next;
        return true;
    }

    // Le azioni e i media esistono solo quando il Loader della scheda è attivo.
    readonly property bool fullList: settings.ListWidth === "Full"
    readonly property int titleAlignment: settings.ListTitleAlignment === "Right" ? Text.AlignRight :
        settings.ListTitleAlignment === "Center" ? Text.AlignHCenter : Text.AlignLeft
    readonly property var panelActions: panel && panel.item ? panel.item.actionScope : null
    readonly property var panelMedia: panel && panel.item ? panel.item.mediaList : null
    property bool gameLocked: false

    onFullListChanged: {
        if (fullList) {
            galleryOpen = false;
            gameLocked = false;
            if (softwarelist && collectionControls && activeFocus &&
                    !softwarelist.activeFocus && !collectionControls.activeFocus)
                activateContent();
        }
        refreshHelp();
    }

    function pointGame(index) {
        if (gameLocked || index < 0 || index >= softwarelist.count) return;
        softwarelist.forceActiveFocus();
        softwarelist.currentIndex = index;
    }

    function selectListGame(index, byMouse) {
        if (index < 0 || index >= softwarelist.count) return;
        softwarelist.forceActiveFocus();
        softwarelist.currentIndex = index;
        if (fullList) {
            gameLocked = false;
            var selectedGame = verticalGames.currentGame(index);
            if (!selectedGame) return;
            storedCollectionGameIndex = index;
            currentGame = selectedGame;
            sfxAccept.play();
            launchGame(selectedGame);
            return;
        }
        gameLocked = true;
        if (!byMouse) focusActions();
    }

    function pointAction(index) {
        if (fullList || !panelActions) return;
        panelActions.forceActiveFocus();
        root.actionIndex = index;
    }

    property real itemheight: vpx(settings.ListDensity === "Compact" ? 30 : settings.ListDensity === "Large" ? 48 : 38)
    property real titleSize: vpx(settings.ListDensity === "Compact" ? 16 : settings.ListDensity === "Large" ? 23 : 19)
    property bool galleryOpen: false
    property int actionIndex: 0
    onActionIndexChanged: if (panelActions && panelActions.activeFocus) refreshHelp()
    readonly property var game: verticalGames.currentGame(softwarelist.currentIndex)
    readonly property var gameMedia: !fullList && settings.ListShowMedia === "Yes" ? Utils.gameMedia(game) : []

    ListCollectionGames { id: verticalGames }

    // Il cambio di gioco ripristina la selezione dei media.
    onGameMediaChanged: {
        if (!panelMedia || !panelActions) return;
        panelMedia.currentIndex = gameMedia.length ? 0 : -1;
        if (panelMedia.currentIndex >= 0) panelMedia.positionViewAtBeginning();
        if (!game && (panelActions.activeFocus || panelMedia.activeFocus)) activateContent();
    }

    function resetCollection() {
        collectionControls.closeLetterPicker();
        gameLocked = false;
        listRestore.stop();
        restoreGridSelection = false;
        galleryOpen = false;
        softwarelist.currentIndex = softwarelist.count ? 0 : -1;
        if (softwarelist.currentIndex >= 0)
            softwarelist.positionViewAtIndex(0, ListView.Beginning);
    }

    function activateContent() {
        if (!galleryOpen) gameLocked = false;
        if (galleryOpen) {
            mediaScreen.activateContent();
        } else if (softwarelist.count) {
            if (softwarelist.currentIndex < 0) softwarelist.currentIndex = 0;
            softwarelist.forceActiveFocus();
            if (restoreGridSelection) listRestore.restart();
        } else {
            collectionControls.focusFilters();
        }
    }

    // Come nella griglia: verifica il gioco nel modello realmente filtrato.
    function restoreListSelection() {
        if (!restoreGridSelection || !softwarelist.count) return;
        restoreGridSelection = false;
        var fallback = Math.max(0, Math.min(storedCollectionGameIndex, softwarelist.count - 1));
        var lookup = function(i) { return verticalGames.currentGame(i); };
        var index = Utils.findGameIndex(softwarelist.count, lookup, restoreGameIdentity, fallback);
        if (index < 0 && restoreFallbackIdentity)
            index = Utils.findGameIndex(softwarelist.count, lookup, restoreFallbackIdentity, fallback);
        restoreFallbackIdentity = "";
        softwarelist.currentIndex = index >= 0 ? index : fallback;
        storedCollectionGameIndex = softwarelist.currentIndex;
        softwarelist.forceLayout();
        softwarelist.positionViewAtIndex(softwarelist.currentIndex, ListView.Contain);
    }

    Timer {
        id: listRestore
        interval: 200
        repeat: false
        onTriggered: root.restoreListSelection()
    }

    function focusActions() {
        if (fullList || !game || !panelActions) return;
        gameLocked = true;
        actionIndex = 0;
        panelActions.forceActiveFocus();
        sfxNav.play();
    }

    function activateAction() {
        if (fullList || !game || !panelActions) return;
        if (actionIndex === 0) launchGame(game);
        else if (actionIndex === 1) {
            sfxToggle.play();
            game.favorite = !game.favorite;
        } else {
            sfxBack.play();
            activateContent();
        }
    }

    function showMedia(index) {
        if (fullList || index < 0 || index >= gameMedia.length) return;
        sfxAccept.play();
        galleryOpen = true;
        mediaScreen.openAt(index);
    }

    function closeMedia() {
        if (!galleryOpen) return;
        galleryOpen = false;
        sfxBack.play();
        if (gameMedia.length && panelMedia) panelMedia.forceActiveFocus();
        else activateContent();
        refreshHelp();
    }

    // La navigazione per lettera usa il modello filtrato e ordinato.
    function letterGroupsForView() {
        var titles = [];
        for (var i = 0; i < softwarelist.count; i++) {
            var item = verticalGames.currentGame(i);
            titles.push(item ? item.title : "");
        }
        return Utils.letterGroups(titles);
    }

    function goToLetter(gameIndex, letter) {
        if (sortByIndex !== 0 || gameIndex < 0 || gameIndex >= softwarelist.count) return;
        softwarelist.forceActiveFocus();
        softwarelist.currentIndex = gameIndex;
        letterOverlay.showLetter(letter);
        sfxToggle.play();
        gameLocked = false;
        softwarelist.positionViewAtIndex(gameIndex, ListView.Contain);
    }

    function navigateLetter(direction) {
        if (sortByIndex !== 0 || !softwarelist.count) return;
        var titles = [];
        for (var i = 0; i < softwarelist.count; i++) {
            var item = verticalGames.currentGame(i);
            titles.push(item ? item.title : "");
        }
        var next = Utils.nextGroupIndex(titles, softwarelist.currentIndex, direction);
        if (next >= 0) {
            gameLocked = false;
            softwarelist.currentIndex = next;
            letterOverlay.showLetter(Utils.titleGroup(titles[next]).toUpperCase());
            sfxToggle.play();
        }
    }

    function refreshHelp() {
        if (!root.activeFocus || galleryOpen || letterPickerOpen || !softwarelist ||
                !letterHelp || !listHelp || !panelHelp ||
                letterHelp.count < 4 || listHelp.count < 4 || panelHelp.count < 2) return;

        if (softwarelist.activeFocus) {
            var acceptLabel = fullList ? "Launch" : "Select";
            if (letterHelp.get(3).name !== acceptLabel) letterHelp.setProperty(3, "name", acceptLabel);
            if (listHelp.get(3).name !== acceptLabel) listHelp.setProperty(3, "name", acceptLabel);
            currentHelpbarModel = sortByIndex === 0 ? letterHelp : listHelp;
        } else if (panelActions && panelActions.activeFocus) {
            var actionLabel = actionIndex === 0 ? "Launch" :
                actionIndex === 1 ? "Toggle favorite" : "Back";
            if (panelHelp.get(1).name !== actionLabel) panelHelp.setProperty(1, "name", actionLabel);
            currentHelpbarModel = panelHelp;
        } else if (panelMedia && panelMedia.activeFocus) {
            if (panelHelp.get(1).name !== "Select") panelHelp.setProperty(1, "name", "Select");
            currentHelpbarModel = panelHelp;
        }
        // Filtri e Alfabeto hanno una propria guida: non sovrascriverla.
    }

    LetterOverlay { id: letterOverlay }

    CollectionControls {
        id: collectionControls
        requestLetterGroups: function() { return root.letterGroupsForView(); }
        onLetterChosen: root.goToLetter(gameIndex, letter)
        z: collectionControls.letterOpen ? 50 : 5
        anchors { top: parent.top; left: parent.left; right: parent.right
                  leftMargin: globalMargin; rightMargin: globalMargin }
        onPlatformRequested: focusPlatformBar()
        onContentRequested: activateContent()
        onSortChanged: { root.gameLocked = false; root.refreshHelp(); }
        onActiveFocusChanged: root.refreshHelp()
    }

    ListView {
        id: softwarelist
        interactive: false
        keyNavigationEnabled: true

        PointerTarget {
            parent: softwarelist
            priority: 1
            hoverable: false
            clickable: false
            wheelable: true
            onScrolled: { if (softwarelist.count) { root.gameLocked = false; softwarelist.forceActiveFocus(); softwarelist.currentIndex = Math.max(0, Math.min(softwarelist.count - 1, softwarelist.currentIndex + direction)); } }
        }
        keyNavigationWraps: false
        focus: true
        clip: true
        anchors { top: collectionControls.bottom; topMargin: vpx(8)
                  left: parent.left; leftMargin: globalMargin
                  bottom: parent.bottom }
        width: Math.max(1, (root.width - 2 * globalMargin - (root.fullList ? 0 : vpx(16))) *
                        Utils.listWidthRatio(settings.ListWidth))
        model: verticalGames.games
        spacing: vpx(2)
        bottomMargin: helpMargin + vpx(8)
        preferredHighlightBegin: 0
        preferredHighlightEnd: Math.max(0, height - bottomMargin)
        highlightRangeMode: ListView.ApplyRange
        highlightMoveDuration: 100

        Component.onCompleted: {
            currentIndex = count ? Math.max(0, Math.min(storedCollectionGameIndex, count - 1)) : -1;
            if (currentIndex >= 0) positionViewAtIndex(currentIndex, ListView.Contain);
        }
        onCountChanged: {
            root.gameLocked = false;
            if (!count) {
                currentIndex = -1;
                // Non lasciare il focus nelle azioni, nei media o nell'elenco vuoto.
                root.galleryOpen = false;
                if (root.activeFocus && collectionControls && !collectionControls.activeFocus)
                    collectionControls.focusFilters();
                return;
            }
            if (currentIndex < 0) currentIndex = 0;
            if (restoreGridSelection) listRestore.restart();
        }
        onCurrentIndexChanged: {
            if (currentIndex >= 0 && activeFocus) {
                currentGameIndex = currentIndex;
                storedCollectionGameIndex = currentIndex;
                currentGame = verticalGames.currentGame(currentIndex);
            }
        }
        onActiveFocusChanged: {
            if (activeFocus) {
                currentGame = verticalGames.currentGame(currentIndex);
                if (currentIndex >= 0) storedCollectionGameIndex = currentIndex;
            }
            root.refreshHelp();
        }

        delegate: Item {
            id: row
            PointerTarget {
                priority: 10
                onPointed: { root.pointGame(index); }
                onClicked: { root.selectListGame(index, true); }
            }
            width: softwarelist.width
            height: root.itemheight
            readonly property bool selected: ListView.isCurrentItem
            readonly property bool isFavorite: !!modelData && modelData.favorite
            readonly property bool leftAligned: root.titleAlignment === Text.AlignLeft
            readonly property bool centered: root.titleAlignment === Text.AlignHCenter
            readonly property real sidePadding: vpx(15)
            readonly property real heartSize: vpx(17)
            readonly property real heartGap: vpx(5)
            readonly property real heartLane: heartSize + heartGap
            // Left e Right riservano una colonna anche ai giochi non preferiti.
            // Center riserva spazio solo se il cuore è effettivamente visibile.
            readonly property real reservedHeartWidth: centered && !isFavorite ? 0 : heartLane
            z: selected && softwarelist.activeFocus ? 10 : 1

            FocusOutline {
                anchors.fill: parent
                anchors.margins: vpx(3)
                focused: row.selected && softwarelist.activeFocus
                cornerRadius: vpx(9)
            }
            Text {
                id: rowTitle
                // Con Center il testo è centrato nello spazio residuo:
                // il baricentro del gruppo testo + cuore coincide col centro riga.
                x: row.sidePadding + (row.leftAligned ? row.heartLane : 0)
                width: Math.max(0, row.width - 2 * row.sidePadding - row.reservedHeartWidth)
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: root.titleAlignment
                text: modelData ? modelData.title : ""
                textFormat: Text.PlainText
                color: theme.text
                font.family: subtitleFont.name
                font.pixelSize: root.titleSize
                font.bold: row.selected
                opacity: row.selected ? 1 : 0.78
                elide: Text.ElideRight
            }
            FavoriteHeart {
                id: favorite
                gameData: modelData
                interactive: false
                glyphInset: 0
                // Center: segue il bordo realmente dipinto, anche con elisione.
                // Left/Right: posizione fissa della colonna dei preferiti.
                x: row.leftAligned ? row.sidePadding :
                    row.centered ? rowTitle.x + (rowTitle.width +
                        Math.min(rowTitle.width, rowTitle.contentWidth)) / 2 + row.heartGap :
                    row.width - row.sidePadding - width
                anchors.verticalCenter: parent.verticalCenter
                width: row.heartSize
                height: width
                visible: row.isFavorite
            }
        }

        Keys.onUpPressed: { noteVerticalNavigation(-1, event.isAutoRepeat);
            root.gameLocked = false;
            sfxNav.play();
            if (currentIndex <= 0) collectionControls.focusFilters();
            else decrementCurrentIndex();
        }
        Keys.onDownPressed: { noteVerticalNavigation(1, event.isAutoRepeat); root.gameLocked = false; if (count) { sfxNav.play(); incrementCurrentIndex(); } }
        Keys.onRightPressed: { noteKeyboardInput(); if (!root.fullList) root.focusActions() }
        Keys.onLeftPressed: { noteKeyboardInput(); }
    }

    PointerScrollBar {
        view: softwarelist
        x: vpx(4)
        y: softwarelist.y
        width: Math.max(vpx(12), globalMargin - vpx(8))
        height: Math.max(0, softwarelist.height - helpMargin)
        enabled: !root.galleryOpen && visible
    }

    GridScrollFade {
        view: softwarelist
        rightPanelStart: panel.visible ? panel.x : width
        rightPanelEnd: panel.visible ? panel.x + panel.width : width
        viewport: Qt.rect(softwarelist.x, softwarelist.y, softwarelist.width, softwarelist.height)
        topFadeEnabled: !(softwarelist.activeFocus && softwarelist.currentIndex === 0)
        z: 2
    }

    // Pannello stabile: copertina, informazioni, azioni, poi solo i media.
    Loader {
        id: panel
        z: 3
        clip: true
        anchors { top: softwarelist.top; bottom: parent.bottom
                  left: softwarelist.right; leftMargin: root.fullList ? 0 : vpx(16)
                  right: parent.right; rightMargin: globalMargin }
        active: !root.fullList
        visible: active && !!root.game
        sourceComponent: panelComponent
    }

    Component {
        id: panelComponent
        Item {
            id: panelBody
            property alias actionScope: actions
            property alias mediaList: media

            Image {
                id: backdrop
                anchors.fill: parent
                asynchronous: true
                source: Utils.detailBackground(root.game, settings.ListBackground)
                sourceSize: Qt.size(Math.max(1, width), Math.max(1, height))
                fillMode: Image.PreserveAspectCrop
            }
            Rectangle {
                anchors.fill: parent
                color: theme.main
                opacity: 0.92
                visible: settings.ListBackground !== "None"
            }
            ScanlineOverlay {
                visible: settings.ListBackground !== "None" && settings.ListShowScanlines === "Yes" &&
                         backdrop.status === Image.Ready
            }
            BackgroundTopFade { visible: settings.ListBackground !== "None" }
            HelpFade { }

            Item {
                id: panelContent
                anchors { fill: parent; margins: vpx(12); bottomMargin: helpMargin + vpx(12) }

                Item {
                    id: hero
                    anchors { top: parent.top; left: parent.left; right: parent.right }
                    // Prima si riservano azioni e media, poi si usa lo spazio residuo
                    // per la locandina e il testo. Nessuno scorrimento del pannello.
                    readonly property bool detailed: settings.ListGameView === "Details"
                    readonly property real maxHeight: Utils.listHeroSpace(
                        panelContent.height, actions.height, mediaSection.height, vpx(16))
                    clip: true
                    height: detailed ? Math.min(maxHeight, Math.max(vpx(32),
                        cover.status === Image.Ready ? cover.paintedHeight + vpx(6) : vpx(46),
                        information.implicitHeight)) : Math.min(maxHeight, panelContent.height * 0.48)

                    // Larghezza stabile; copertine verticali, orizzontali e 3D
                    // mantengono le proporzioni e partono dall'alto.
                    Item {
                        id: coverSlot
                        anchors { left: parent.left; top: parent.top }
                        height: hero.maxHeight
                        width: Math.min(parent.width * 0.34, vpx(310))
                        visible: hero.detailed
                        RoundedArtwork {
                            id: cover
                            anchors.fill: parent
                            anchors.margins: vpx(3)
                            alignTop: true
                            source: hero.detailed && root.game ? Utils.boxArt(root.game) : ""
                            sourceSize: Qt.size(Math.max(1, width), Math.max(1, height))
                            fillMode: Image.PreserveAspectFit
                            asynchronous: true
                        }
                        Text {
                            anchors.fill: parent
                            anchors.margins: vpx(8)
                            text: "No artwork"
                            visible: cover.status === Image.Null || cover.status === Image.Error
                            color: theme.text
                            opacity: 0.65
                            font.family: bodyFont.name
                            font.pixelSize: vpx(16)
                            wrapMode: Text.WordWrap
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignTop
                        }
                    }

                    Column {
                        id: information
                        height: hero.height
                        clip: true
                        visible: hero.detailed
                        anchors { left: coverSlot.right; leftMargin: vpx(14)
                                  right: parent.right; top: parent.top }
                        spacing: vpx(7)
                        FavoriteTitle {
                            width: parent.width
                            height: Math.min(implicitHeight, vpx(72))
                            gameData: root.game
                            font.pixelSize: vpx(30)
                            wrapMode: Text.WordWrap
                            maximumLineCount: 2
                        }

                        Text {
                            width: parent.width
                            text: root.game ? "Publisher: " + (root.game.publisher || "—") +
                                  "   •   Players: " + (root.game.players || "—") : ""
                            color: theme.accent
                            font.family: subtitleFont.name
                            font.pixelSize: vpx(16)
                            wrapMode: Text.WordWrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                        }
                        Text {
                            width: parent.width
                            text: root.game ? "Genre: " + (root.game.genre || "—") +
                                  "   •   Rating: " + (root.game.rating ? Math.round(root.game.rating * 100) + "%" : "—") : ""
                            color: theme.accent
                            font.family: subtitleFont.name
                            font.pixelSize: vpx(16)
                            wrapMode: Text.WordWrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                        }
                        Text {
                            width: parent.width
                            height: Math.min(implicitHeight, Math.max(0, hero.maxHeight - y))
                            text: root.game ? root.game.description || root.game.summary || "No description available" : ""
                            color: theme.text
                            font.family: bodyFont.name
                            font.pixelSize: vpx(17)
                            wrapMode: Text.WordWrap
                            elide: Text.ElideRight
                            clip: true
                        }
                    }

                    // Modalità sintetiche indipendenti da Game Details.
                    Image {
                        id: listLogo
                        anchors.fill: parent
                        anchors.margins: vpx(40)
                        source: settings.ListGameView === "Game Logo" && root.game ? Utils.logo(root.game) : ""
                        sourceSize: Qt.size(Math.max(1, width), Math.max(1, height))
                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
                        visible: settings.ListGameView === "Game Logo" && status === Image.Ready
                    }
                    FavoriteTitle {
                        anchors.fill: parent
                        anchors.margins: vpx(12)
                        visible: settings.ListGameView === "Game Title" ||
                                 (settings.ListGameView === "Game Logo" &&
                                  (listLogo.status === Image.Null || listLogo.status === Image.Error))
                        gameData: root.game
                        centered: true
                        font.pixelSize: vpx(48)
                        fontSizeMode: Text.Fit
                        minimumPixelSize: vpx(16)
                        wrapMode: Text.WordWrap
                        style: Text.Outline
                        styleColor: theme.light ? "#B3FFFFFF" : "#99000000"
                    }
                    FavoriteHeart {
                        gameData: root.game
                        visible: listLogo.visible && !!root.game
                        x: Math.min(hero.width - width, listLogo.x +
                            (listLogo.width + listLogo.paintedWidth) / 2 + vpx(6))
                        y: listLogo.y + listLogo.height / 2 - height / 2
                    }

                }

                // I pulsanti condividono grafica e comportamento con GameView.
                FocusScope {
                    id: actions
                    anchors { top: hero.bottom; left: parent.left; right: parent.right }
                    height: vpx(64)
                    onActiveFocusChanged: root.refreshHelp()
                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: vpx(2)
                        Details.Button {
                            height: actions.height
                            text: "Play game"
                            accentFill: true
                            selected: actions.activeFocus && root.actionIndex === 0
                            PointerTarget {
                                priority: 10
                                onPointed: { root.pointAction(0); }
                                onClicked: { root.pointAction(0); root.activateAction(); }
                            }
                        }
                        Details.Button {
                            height: actions.height
                            icon: root.game && root.game.favorite ?
                                "../assets/images/icon_unheart.svg" : "../assets/images/icon_heart.svg"
                            selected: actions.activeFocus && root.actionIndex === 1
                            PointerTarget {
                                priority: 10
                                onPointed: { root.pointAction(1); }
                                onClicked: { root.pointAction(1); root.activateAction(); }
                            }
                        }
                        Details.Button {
                            height: actions.height
                            icon: "../assets/images/icon_back.svg"
                            iconSize: vpx(19)
                            selected: actions.activeFocus && root.actionIndex === 2
                            PointerTarget {
                                priority: 10
                                onPointed: { root.pointAction(2); }
                                onClicked: { root.pointAction(2); root.activateAction(); }
                            }
                        }
                    }
                    Keys.onLeftPressed: { noteKeyboardInput();
                        if (root.actionIndex === 0) root.activateContent();
                        else root.actionIndex--;
                        sfxNav.play();
                    }
                    Keys.onRightPressed: { noteKeyboardInput();
                        if (root.actionIndex < 2) { root.actionIndex++; sfxNav.play(); }
                    }
                    Keys.onUpPressed: { noteKeyboardInput(); sfxNav.play(); collectionControls.focusFilters(); }
                    Keys.onDownPressed: { noteKeyboardInput(); if (media.count) { sfxNav.play(); media.forceActiveFocus(); } }
                }

                Item {
                    id: mediaSection
                    anchors { top: actions.bottom; left: parent.left; right: parent.right }
                    // Anche con una viewport molto bassa, lascia spazio alle azioni e
                    // alla parte superiore; normalmente conserva la dimensione dei media.
                    height: visible ? Math.min(
                        Math.max(vpx(76), Math.min(panelContent.height * 0.29, vpx(218))) + mouseScrollSpace,
                        Math.max(0, panelContent.height - actions.height - vpx(48))) : 0
                    visible: root.gameMedia.length > 0
                    Text {
                        id: mediaLabel
                        anchors.top: parent.top
                        text: "Media"
                        color: theme.text
                        font.family: subtitleFont.name
                        font.pixelSize: vpx(18)
                        font.bold: true
                    }
                    PointerScrollBar {
                        view: media
                        horizontal: true
                        x: 0
                        y: parent.height - mouseScrollSpace
                        width: parent.width
                        height: mouseScrollSpace
                        enabled: !root.galleryOpen && visible
                    }
                    ListView {
                        id: media
                        interactive: false
                        keyNavigationEnabled: true
                        keyNavigationWraps: false
                        clip: true
                        anchors { left: parent.left; right: parent.right; top: mediaLabel.bottom
                                  topMargin: vpx(5); bottom: parent.bottom; bottomMargin: mouseScrollSpace }
                        orientation: ListView.Horizontal
                        model: root.gameMedia
                        spacing: vpx(5)
                        currentIndex: count ? 0 : -1
                        onActiveFocusChanged: root.refreshHelp()
                        delegate: Details.MediaItem {
                            width: Math.max(1, Math.min(media.height, vpx(172)))
                            height: media.height
                            mediaItem: modelData
                            selected: ListView.isCurrentItem && media.activeFocus
                            inactiveOpacity: 0.25
                            onActivated: root.showMedia(index)
                            PointerTarget {
                                priority: 10
                                onPointed: { media.forceActiveFocus(); media.currentIndex = index; }
                                onClicked: { media.forceActiveFocus(); media.currentIndex = index; root.showMedia(index); }
                            }
                        }
                        Keys.onUpPressed: { noteKeyboardInput(); sfxNav.play(); actions.forceActiveFocus(); }
                        Keys.onDownPressed: { noteKeyboardInput(); }
                        Keys.onLeftPressed: { noteKeyboardInput();
                            if (currentIndex <= 0) root.activateContent();
                            else decrementCurrentIndex();
                            sfxNav.play();
                        }
                        Keys.onRightPressed: { noteKeyboardInput(); sfxNav.play(); incrementCurrentIndex(); }
                    }
                }
            }
        }
    }

    EmptyCollection {
        anchors.top: softwarelist.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.bottomMargin: helpMargin
        visible: softwarelist.count === 0
        favoritesOnly: showFavs
        sourceCount: verticalGames.sourceCount
        z: 3
    }

    // Nessun video automatico nel pannello: solo il player della galleria.
    Details.MediaView {
        id: mediaScreen
        anchors.fill: parent
        z: 15
        gameTitle: root.game ? root.game.title : ""
        mediaModel: root.gameMedia
        visible: !root.fullList && root.galleryOpen
        enabled: !root.fullList && root.galleryOpen
        onClose: root.closeMedia()
        onPlatformRequested: focusPlatformBar()
    }

    Keys.onPressed: { noteKeyboardInput();
        if (api.keys.isAccept(event)) {
            event.accepted = true;
            if (event.isAutoRepeat) return;
            if (softwarelist.activeFocus && game) selectListGame(softwarelist.currentIndex, false);
            else if (panelActions && panelActions.activeFocus) activateAction();
            else if (panelMedia && panelMedia.activeFocus) showMedia(panelMedia.currentIndex);
        } else if (api.keys.isCancel(event)) {
            event.accepted = true;
            if (event.isAutoRepeat) return;
            if (galleryOpen) closeMedia();
            else if ((panelActions && panelActions.activeFocus) ||
                     (panelMedia && panelMedia.activeFocus)) { sfxBack.play(); activateContent(); }
            else if (softwarelist.activeFocus) { gameLocked = false; sfxBack.play(); collectionControls.focusFilters(); }
            else backToPlatformBar();
        } else if (!event.isAutoRepeat && softwarelist.activeFocus) {
            if (api.keys.isFilters(event)) {
                event.accepted = true;
                sfxToggle.play();
                toggleFavs();
            } else if (api.keys.isDetails(event)) {
                event.accepted = true;
                if (game) { sfxToggle.play(); game.favorite = !game.favorite; }
            } else if (api.keys.isPageDown(event) || api.keys.isPageUp(event)) {
                event.accepted = true;
                navigateLetter(api.keys.isPageDown(event) ? 1 : -1);
            }
        }
    }

    ListModel {
        id: letterHelp
        ListElement { name: "Back"; button: "cancel" }
        ListElement { name: "Toggle favorite"; button: "details" }
        ListElement { name: "Filters"; button: "filters" }
        ListElement { name: "Select"; button: "accept" }
        ListElement { name: "Previous letter"; button: "pageUp" }
        ListElement { name: "Next letter"; button: "pageDown" }
    }
    ListModel {
        id: listHelp
        ListElement { name: "Back"; button: "cancel" }
        ListElement { name: "Toggle favorite"; button: "details" }
        ListElement { name: "Filters"; button: "filters" }
        ListElement { name: "Select"; button: "accept" }
    }
    ListModel {
        id: panelHelp
        ListElement { name: "Back"; button: "cancel" }
        ListElement { name: "Select"; button: "accept" }
    }
    onActiveFocusChanged: refreshHelp()
}
