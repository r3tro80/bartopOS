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

import QtQuick 2.8
import QtGraphicalEffects 1.0
import QtQml.Models 2.10
import "../Global"
import "../GridView" as Grid
import "../Lists"
import "../utils.js" as Utils

FocusScope {
    id: root

    function pointAction(index, restore) {
        var changed = content.currentIndex !== 0 || !menu.activeFocus;
        content.currentIndex = 0;
        menu.forceActiveFocus();
        menu.currentIndex = index;
        if (changed || restore) root.restoreHero();
    }

    function pointMedia(index) {
        content.currentIndex = media.ObjectModel.index;
        media.collectionList.forceActiveFocus();
        media.currentIndex = index;
    }

    property var game: api.allGames.get(0)
    property bool galleryOpen: false
    readonly property var gameMedia: settings.DetailsShowMedia === "Yes" ? mediaArray() : []
    readonly property real heroHeight: Math.min(vpx(450), Math.max(vpx(150), height * 0.48))
    readonly property real actionsTop: header.height + heroHeight
    readonly property real heroGap: vpx(24)
    // Il blocco informativo segue lo scorrimento reale della lista, non il focus.
    readonly property real heroOffset: content.headerItem ?
        Math.min(0, content.headerItem.y - content.contentY) : 0

    // La conferma segue il contenuto realmente selezionato, non la schermata.
    readonly property string acceptHelpLabel: !content || !content.activeFocus ? "" :
        content.currentIndex === 0 ? (!menu || !menu.activeFocus ? "" :
            menu.currentIndex === 0 ? "Launch" :
            menu.currentIndex === 1 ? "Toggle favorite" :
            menu.currentIndex === 2 ? "Back" : "") :
        content.currentIndex === 1 ? "Select" :
        (content.currentIndex === 2 || content.currentIndex === 3) ? "View details" : ""

    function refreshHelp() {
        // La galleria e la barra dei sistemi gestiscono la propria guida.
        if (!root.activeFocus || galleryOpen || !acceptHelpLabel ||
                !gameviewHelpModel || gameviewHelpModel.count < 2) return;
        if (gameviewHelpModel.get(1).name !== acceptHelpLabel)
            gameviewHelpModel.setProperty(1, "name", acceptHelpLabel);
        currentHelpbarModel = gameviewHelpModel;
    }

    onAcceptHelpLabelChanged: refreshHelp()

    function activateContent() {
        if (galleryOpen) mediaScreen.activateContent();
        else content.forceActiveFocus();
    }
    property string favIcon: game && game.favorite ? "../assets/images/icon_unheart.svg" : "../assets/images/icon_heart.svg"
    property string collectionShortName: game && game.collections.count ? game.collections.get(0).shortName : ""
    property bool iamsteam: game ? (collectionShortName == "steam") : false
    readonly property bool canPlayVideo: settings.GameBackground === "Video"
    readonly property real detailsOpacity: settings.GameDetailsView === "Details" ? 1 : 0
    readonly property bool showLogo: settings.GameDetailsView === "Game Logo"
    readonly property bool showTitle: settings.GameDetailsView === "Game Title" ||
        (showLogo && (logo.status === Image.Null || logo.status === Image.Error))
    readonly property bool hasMedia: gameMedia.length > 0
    readonly property bool hasPublisher: !!publisherLoader.item && publisherLoader.item.games.count > 0
    readonly property bool hasGenre: !!genreLoader.item && genreLoader.item.games.count > 0

    // Le raccolte correlate non vengono costruite se l'opzione è disattivata.
    Loader {
        id: publisherLoader
        active: settings.ShowRelatedGames === "Yes" && !!game && !!game.publisher
        sourceComponent: ListPublisher { publisher: root.game ? root.game.publisher : ""; max: 10 }
    }
    Loader {
        id: genreLoader
        active: settings.ShowRelatedGames === "Yes" && !!game && game.genreList.length > 0
        sourceComponent: ListGenre { genre: root.game && root.game.genreList.length ? root.game.genreList[0] : ""; max: 10 }
    }

    // Le sezioni invisibili hanno altezza zero e non entrano nella navigazione.
    function sectionAvailable(index) {
        return index === 0 || (index === 1 && hasMedia) ||
            (index === 2 && hasPublisher) || (index === 3 && hasGenre);
    }

    function moveSection(direction) {
        for (var i = content.currentIndex + direction; i >= 0 && i < content.count; i += direction) {
            if (sectionAvailable(i)) {
                content.currentIndex = i;
                return;
            }
        }
        if (direction < 0) {
            root.restoreHero();
            focusGamePlatformBar();
        }
    }

    // Unisce screenshot, video e sfondi in un elenco
    function mediaArray() {
        return Utils.gameMedia(game);
    }

    // Qt può riposizionare la ListView dopo il cambio del delegate corrente.
    // Ripristino differito dopo il movimento del focus, senza polling.
    function restoreHero() {
        if (!content || content.currentIndex !== 0) return;
        content.forceLayout();
        content.positionViewAtBeginning();
        if (heroRestore) heroRestore.restart();
    }

    Timer {
        id: heroRestore
        interval: 220
        repeat: false
        onTriggered: if (content.currentIndex === 0) {
            content.forceLayout();
            content.positionViewAtBeginning();
        }
    }

    // Ripristina la schermata allo stato iniziale
    function reset() {
        if (!content || !menu || !media || !list1 || !list2 || !mediaScreen) return;
        content.currentIndex = 0;
        menu.currentIndex = 0;
        media.savedIndex = 0;
        list1.savedIndex = 0;
        list2.savedIndex = 0;
        galleryOpen = false;
        if (root.activeFocus) menu.forceActiveFocus();
        restoreHero();
        toggleVideo(true);
    }

    // Mostra o nasconde la galleria
    function showMedia(index) {
        if (index < 0 || index >= gameMedia.length) return;
        sfxAccept.play();
        toggleVideo(false);
        galleryOpen = true;
        mediaScreen.openAt(index);
        mediaScreen.forceActiveFocus();
    }

    function closeMedia() {
        if (!galleryOpen) return;
        sfxBack.play();
        galleryOpen = false;
        content.forceActiveFocus();
        toggleVideo(content.currentIndex === 0);
        refreshHelp();
    }

    onGameChanged: reset();
    Component.onCompleted: reset();

    anchors.fill: parent

    property bool videoRequested: true

    // Sospende l'anteprima anche quando viene aperta la galleria multimediale.
    function toggleVideo(toggle) {
        videoRequested = toggle;
    }

    PreviewPlayer {
        id: detailPreview
        contextLabel: "game details"
        posterSource: screenshot.actualBackground || ""
        anchors.fill: parent
        requested: root.activeFocus && videoRequested && canPlayVideo &&
                   content.currentIndex === 0 && !galleryOpen
        mediaSource: game && game.assets.videoList.length ? game.assets.videoList[0] : ""
        muted: settings.AllowVideoPreviewAudio === "No"
        delay: 200
    }

    // Sfondo
    Image {
        id: screenshot

        anchors.fill: parent
        asynchronous: true
        property var actualBackground: Utils.detailBackground(game, settings.GameBackground)
        source: actualBackground || ""
        sourceSize: Qt.size(Math.max(1, width), Math.max(1, height))
        fillMode: Image.PreserveAspectCrop
        smooth: true
        Behavior on opacity { NumberAnimation { duration: 500 } }
        opacity: detailPreview.ready ? 0 : 1
    }

    // Scanline
    ScanlineOverlay {
        visible: !iamsteam && settings.GameBackground !== "None" && settings.ShowScanlines === "Yes"
    }

    BackgroundTopFade {
        visible: settings.GameBackground !== "None"
    }

    // Logo del gioco
    Image {
        id: logo

        anchors {
            top: parent.top; topMargin: root.heroOffset
            left: parent.left; leftMargin: vpx(300)
            right: parent.right; rightMargin: vpx(300)
        }
        width: vpx(500)
        height: Math.max(1, root.actionsTop - root.heroGap)
        source: root.showLogo && game ? Utils.logo(game) : ""
        fillMode: Image.PreserveAspectFit
        asynchronous: true
        opacity: detailsScreen.opacity !== 0 ? 0 : 1
        Behavior on opacity { NumberAnimation { duration: 200 } }
        z: 0
        visible: false
    }

    DropShadow {
        id: logoshadow

        anchors.fill: logo
        horizontalOffset: 8
        verticalOffset: 15
        radius: 0.5
        samples: 12
        color: "#000000"
        source: logo
        opacity: detailsScreen.opacity !== 0 ? 0 : 1
        Behavior on opacity { NumberAnimation { duration: 200 } }
        visible: root.showLogo && logo.status === Image.Ready
    }

    // Un solo testo; l'effetto rende l'ombra dietro i caratteri bianchi.
    Text {
        id: gametitle
        text: game ? game.title : ""
        anchors {
            top: logo.top
            left: parent.left; leftMargin: vpx(45)
            right: parent.right; rightMargin: vpx(45)
            bottom: logo.bottom
        }
        color: theme.text
        font.family: titleFont.name
        font.pixelSize: vpx(80)
        font.bold: true
        horizontalAlignment: Text.AlignHCenter
        font.capitalization: Font.AllUppercase
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        wrapMode: Text.WordWrap
        lineHeight: 0.8
        visible: false
    }

    Rectangle {
        anchors.fill: gametitle
        color: theme.main
        opacity: 0.68
        visible: theme.light && root.showTitle && settings.GameBackground !== "None"
    }

    DropShadow {
        anchors.fill: gametitle
        source: gametitle
        horizontalOffset: vpx(2)
        verticalOffset: vpx(3)
        radius: vpx(5)
        samples: 11
        color: theme.light ? "#44000000" : "#cc000000"
        visible: root.showTitle
    }

    // Gradiente
    LinearGradient {
        id: bggradient

        width: parent.width
        height: parent.height/2
        start: Qt.point(0, 0)
        end: Qt.point(0, height)
        gradient: Gradient {
            GradientStop { position: 0.0; color: theme.gradientstart }
            GradientStop { position: 0.7; color: theme.gradientend }
        }
        y: Math.max(-height, height + root.heroOffset)
    }

    Rectangle {
        id: overlay

        color: theme.gradientend
        anchors {
            left: parent.left; right: parent.right
            top: bggradient.bottom; bottom: parent.bottom
        }
    }

    // Nelle modalità titolo e logo il cuore segue l'ingombro dipinto.
    // In Details il titolo informativo contiene già il cuore condiviso.
    FavoriteHeart {
        gameData: root.game
        visible: !!root.game && (root.showTitle ||
            (root.showLogo && logo.status === Image.Ready))
        x: Math.min(root.width - width - vpx(8), root.showTitle ?
            gametitle.x + (gametitle.width + Math.min(gametitle.width, gametitle.contentWidth)) / 2 + vpx(6) :
            logo.x + (logo.width + logo.paintedWidth) / 2 + vpx(6))
        y: (root.showTitle ? gametitle.y + gametitle.height / 2 :
            logo.y + logo.height / 2) - height / 2
    }

    // Schermata dei dettagli
    Item {
        id: detailsScreen

        anchors.fill: parent
        visible: opacity !== 0
        opacity: detailsOpacity
        Behavior on opacity { NumberAnimation { duration: 200 } }

        Rectangle {
            anchors.fill: parent
            color: theme.main
            opacity: 0.9
        }

        Item {
            id: details

            anchors {
                top: parent.top; topMargin: vpx(24) + root.heroOffset
                left: parent.left; leftMargin: vpx(70)
                right: parent.right; rightMargin: vpx(70)
            }
            // Il bordo inferiore della copertina precede la riga dei pulsanti.
            height: Math.max(1, root.actionsTop - vpx(24) - root.heroGap)
            clip: true

            Image {
                id: boxart

                source: root.detailsOpacity > 0 && game ? Utils.boxArt(game) : ""
                height: parent.height
                width: Math.min(parent.width * 0.34, height * (
                    sourceSize.width > 0 && sourceSize.height > 0
                        ? sourceSize.width / sourceSize.height : 0.75))
                clip: true
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                smooth: true
            }

            GameInfo {
                id: info
                gameData: root.game

                anchors {
                    left: boxart.right; leftMargin: vpx(30)
                    top: parent.top; bottom: parent.bottom; right: parent.right
                }
            }
        }
    }

    // La piattaforma è già indicata dalla barra comune.
    Item {
        id: header
        height: vpx(8)
    }

    // Menu del gioco
    ObjectModel {
        id: menuModel

        Button {
            id: button1
            PointerTarget {
                priority: 10
                onPointed: { root.pointAction(0, false); }
                onClicked: { root.pointAction(0, true); sfxAccept.play(); launchGame(game); }
            }

            text: "Play game"
            accentFill: true
            height: parent.height
            selected: ListView.isCurrentItem && menu.activeFocus
            onHighlighted: { menu.currentIndex = ObjectModel.index; content.currentIndex = 0; }
            onActivated:
                if (selected) {
                    sfxAccept.play();
                    launchGame(game);
                } else {
                    sfxNav.play();
                    menu.currentIndex = ObjectModel.index;
                }
        }

        Button {
            id: button3
            PointerTarget {
                priority: 10
                onPointed: { root.pointAction(1, false); }
                onClicked: { root.pointAction(1, true); sfxToggle.play(); if (game) game.favorite = !game.favorite; }
            }

            icon: favIcon
            height: parent.height
            selected: ListView.isCurrentItem && menu.activeFocus
            onHighlighted: { menu.currentIndex = ObjectModel.index; content.currentIndex = 0; }
            onActivated:
                if (selected) {
                    sfxToggle.play();
                    if (game) game.favorite = !game.favorite;
                } else {
                    sfxNav.play();
                    menu.currentIndex = ObjectModel.index;
                }
        }

        Button {
            id: button4
            PointerTarget {
                priority: 10
                onPointed: { root.pointAction(2, false); }
                onClicked: { root.pointAction(2, true); previousScreen(); }
            }

            icon: "../assets/images/icon_back.svg"
            iconSize: vpx(19)
            height: parent.height
            selected: ListView.isCurrentItem && menu.activeFocus
            onHighlighted: { menu.currentIndex = ObjectModel.index; content.currentIndex = 0; }
            onActivated:
                if (selected)
                    previousScreen();
                else {
                    sfxNav.play();
                    menu.currentIndex = ObjectModel.index;
                }
        }
    }

    // Elenco completo
    ObjectModel {
        id: extrasModel

        // Menu del gioco
        ListView {
            id: menu

            // Nessun trascinamento nativo; tastiera e puntatore usano gli stessi indici.
            interactive: false
            keyNavigationEnabled: true

            property bool selected: ListView.isCurrentItem
            z: selected && content.activeFocus ? 10 : 1
            focus: selected
            width: parent.width
            // Margine per il contorno a respiro, anche ai bordi della lista padre.
            height: vpx(64)
            model: menuModel
            orientation: ListView.Horizontal
            spacing: 0
            keyNavigationWraps: true
            Keys.onLeftPressed: { noteKeyboardInput(); sfxNav.play(); decrementCurrentIndex() }
            Keys.onRightPressed: { noteKeyboardInput(); sfxNav.play(); incrementCurrentIndex() }
        }

        HorizontalCollection {
            id: media

            property bool selected: ListView.isCurrentItem && root.hasMedia
            z: selected && content.activeFocus ? 10 : 1
            focus: selected
            visible: root.hasMedia
            enabled: root.hasMedia
            topInset: vpx(30)

            width: root.width - vpx(70) - globalMargin
            height: root.hasMedia ? ((root.width - globalMargin * 2) / 6.0) + vpx(90) + mouseScrollSpace : 0
            title: "Media"
            clip: true
            model: root.gameMedia
            delegate: MediaItem {
                id: mediadelegate
                PointerTarget {
                    priority: 10
                    onPointed: { root.pointMedia(index); }
                    onClicked: { root.pointMedia(index); root.showMedia(index); }
                }

                width: (root.width - globalMargin * 2) / 6.0
                height: width
                selected: ListView.isCurrentItem && media.collectionList.activeFocus
                mediaItem: modelData

                onHighlighted: {
                    sfxNav.play();
                    media.currentIndex = index;
                    content.currentIndex = media.ObjectModel.index;
                }

                onActivated: {
                    if (selected) {
                        showMedia(index);
                    } else {
                        sfxNav.play();
                        media.currentIndex = index;
                        content.currentIndex = media.ObjectModel.index;
                    }
                }
            }

        }

        // Altri giochi del produttore
        HorizontalCollection {
            id: list1

            property bool selected: ListView.isCurrentItem && root.hasPublisher
            z: selected && content.activeFocus ? 10 : 1
            focus: selected
            visible: root.hasPublisher
            enabled: root.hasPublisher
            topInset: vpx(30)
            width: root.width - vpx(70) - globalMargin
            height: root.hasPublisher ? itemHeight + vpx(90) + mouseScrollSpace : 0
            itemWidth: (root.width - globalMargin * 2) / 4.0
            itemHeight: itemWidth * settings.WideRatio

            title: game ? "More games by " + game.publisher : ""
            collectionModel: publisherLoader.item
            model: collectionModel ? collectionModel.games : null
            showInactiveTitles: true
            onListHighlighted: { sfxNav.play(); content.currentIndex = list1.ObjectModel.index; }
        }

        // Altri giochi del genere
        HorizontalCollection {
            id: list2

            property bool selected: ListView.isCurrentItem && root.hasGenre
            z: selected && content.activeFocus ? 10 : 1
            focus: selected
            visible: root.hasGenre
            enabled: root.hasGenre
            topInset: vpx(30)
            width: root.width - vpx(70) - globalMargin
            height: root.hasGenre ? itemHeight + vpx(90) + mouseScrollSpace : 0
            itemWidth: (root.width - globalMargin * 2) / 8.0
            itemHeight: itemWidth / settings.TallRatio

            title: game && game.genreList.length ? "More " + game.genreList[0].toLowerCase() + " games" : ""
            collectionModel: genreLoader.item
            model: collectionModel ? collectionModel.games : null
            showInactiveTitles: true
            onListHighlighted: { sfxNav.play(); content.currentIndex = list2.ObjectModel.index; }
        }

    }

    ListView {
        id: content

        // Nessun trascinamento nativo; tastiera e puntatore usano gli stessi indici.
        interactive: false
        keyNavigationEnabled: true

        PointerTarget {
            parent: content
            priority: 1
            hoverable: false
            clickable: false
            wheelable: true
            onScrolled: { content.forceActiveFocus(); if (direction > 0 || content.currentIndex > 0) root.moveSection(direction); }
        }

        anchors {
            left: parent.left; leftMargin: vpx(70)
            right: parent.right; rightMargin: 0
            top: parent.top; topMargin: header.height
            bottom: parent.bottom
        }
        clip: true
        model: extrasModel
        focus: true
        spacing: 0
        header: Item { height: root.heroHeight }
        snapMode: ListView.NoSnap
        bottomMargin: helpMargin + vpx(20)
        preferredHighlightBegin: 0
        preferredHighlightEnd: Math.max(0, height - bottomMargin)
        highlightRangeMode: ListView.ApplyRange
        highlightMoveDuration: content.currentIndex === 0 ? 0 : 100
        displayMarginEnd: 150
        cacheBuffer: 250
        onCurrentIndexChanged: {
            if (content.currentIndex === 0) {
                root.restoreHero();
                toggleVideo(true);
            } else {
                if (heroRestore) heroRestore.stop();
                toggleVideo(false);
            }
        }
        keyNavigationWraps: false
        Keys.onUpPressed: { noteKeyboardInput(); sfxNav.play(); root.moveSection(-1); }
        Keys.onDownPressed: { noteKeyboardInput(); sfxNav.play(); root.moveSection(1); }

    }

    PointerScrollBar {
        view: content
        x: vpx(4)
        y: content.y
        width: Math.max(vpx(12), globalMargin - vpx(8))
        height: Math.max(0, content.height - helpMargin)
        enabled: !root.galleryOpen && visible
    }

    Grid.GridScrollFade {
        view: content
        viewport: Qt.rect(content.x, content.y, content.width, content.height)
        topFadeEnabled: false
        visible: !root.galleryOpen
    }
    ScrollFade { id: contentFade; view: content; drawBottom: false; visible: !root.galleryOpen }

    MediaView {
        id: mediaScreen

        anchors.fill: parent
        z: 15
        gameTitle: root.game ? root.game.title : ""
        opacity: root.galleryOpen ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 100 } }
        visible: root.galleryOpen || opacity > 0
        enabled: root.galleryOpen

        mediaModel: root.gameMedia
        onClose: closeMedia()
        onPlatformRequested: focusPlatformBar()
    }

    // Gestione input
    Keys.onPressed: { noteKeyboardInput();
        // Indietro
        if (api.keys.isCancel(event) && !event.isAutoRepeat) {
            event.accepted = true;
            if (galleryOpen)
                closeMedia();
            else
                previousScreen();
        }
    }

    // Pulsanti della barra comandi
    ListModel {
        id: gameviewHelpModel

        ListElement {
            name: "Back"
            button: "cancel"
        }
        ListElement {
            name: "Launch"
            button: "accept"
        }
    }

    onActiveFocusChanged: {
        if (activeFocus) {
            if (!galleryOpen) {
                refreshHelp();
                if (mediaScreen && content && content.currentIndex === 0) toggleVideo(true);
            }
        } else {
            toggleVideo(false);
        }
    }

}
