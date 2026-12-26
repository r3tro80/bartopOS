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
import "../Lists"
import "../utils.js" as Utils

FocusScope {
    id: root
    readonly property string acceptHelpLabel: settings.GridGameAction === "Launch game" ? "Launch" : "View details"
    onAcceptHelpLabelChanged: if (gamegrid && gamegrid.activeFocus) refreshGridHelp()

    function refreshGridHelp() {
        if (!gridviewHelpModel || !titlegridviewHelpModel ||
                gridviewHelpModel.count < 4 || titlegridviewHelpModel.count < 4) return;
        if (gridviewHelpModel.get(3).name !== acceptHelpLabel)
            gridviewHelpModel.setProperty(3, "name", acceptHelpLabel);
        if (titlegridviewHelpModel.get(3).name !== acceptHelpLabel)
            titlegridviewHelpModel.setProperty(3, "name", acceptHelpLabel);
        currentHelpbarModel = sortByIndex === 0 ? titlegridviewHelpModel : gridviewHelpModel;
    }
    readonly property bool letterPickerOpen: collectionControls.letterOpen
    readonly property bool pointerTransition: navigationOverlay.visible
    readonly property alias edgeScrollViewport: gamegrid
    readonly property bool edgeScrollAllowed: gridLayoutReady && gamegrid.count > 0 &&
        !letterPickerOpen && !pointerTransition && !restoreGridSelection

    // Lo scroll al bordo usa lo stesso indice e allineamento della navigazione.
    function edgeScrollStep(direction) {
        if (!edgeScrollAllowed) return false;
        gamegrid.forceActiveFocus();
        return moveGridVertically(direction, true, true);
    }

    function pointGame(index) {
        if (index < 0 || index >= gamegrid.count) return;
        if (gamegrid.currentIndex !== index || !gamegrid.activeFocus) {
            gamegrid.forceActiveFocus();
            gamegrid.currentIndex = index;
            root.alignCurrentGame();
        }
    }

    // Ignora attivazioni senza un gioco selezionato.
    function gameActivated() {
        var game = list.currentGame(gamegrid.currentIndex);
        if (!game) return;
        storedCollectionGameIndex = gamegrid.currentIndex;
        if (settings.GridGameAction === "Launch game") {
            sfxAccept.play();
            launchGame(game);
        } else {
            gameDetails(game);
        }
    }

    // Al rientro cerca una sola volta il gioco nel modello corrente;
    // se non esiste più, conserva il più vicino indice valido.
    function restoreLaunchedGame() {
        if (!restoreGridSelection || !gamegrid.count) return false;
        restoreGridSelection = false;
        var fallback = Math.max(0, Math.min(storedCollectionGameIndex, gamegrid.count - 1));
        var identity = restoreGameIdentity || Utils.gameIdentity(currentGame);
        var found = Utils.findGameIndex(gamegrid.count, function(i) {
            return list.currentGame(i);
        }, identity, fallback);
        if (found < 0 && restoreFallbackIdentity)
            found = Utils.findGameIndex(gamegrid.count, function(i) {
                return list.currentGame(i);
            }, restoreFallbackIdentity, fallback);
        restoreFallbackIdentity = "";
        var index = found >= 0 ? found : fallback;
        debugLog("grid restore index=" + index + " expected=" +
            (currentGame ? currentGame.title : "unknown") + " actual=" +
            (list.currentGame(index) ? list.currentGame(index).title : "none"));
        storedCollectionGameIndex = index;
        gamegrid.currentIndex = index;
        // Il focus precede il posizionamento per non far prevalere
        // lo scorrimento automatico della griglia.
        if (root.activeFocus) gamegrid.forceActiveFocus();
        gamegrid.forceLayout();
        gamegrid.positionViewAtIndex(index, GridView.Contain);
        root.alignCurrentGame();
        alignTimer.index = index;
        alignTimer.restart();
        return true;
    }

    // La viewport si estende sotto la guida, la selezione invece rimane
    // nell'intervallo di navigazione. Riallinea usando il delegate reale.
    function alignCurrentGame() {
        if (gamegrid.currentIndex < 0) return;
        gamegrid.cancelFlick();
        gamegrid.forceLayout();
        if (!gamegrid.currentItem) {
            gamegrid.positionViewAtIndex(gamegrid.currentIndex, GridView.Contain);
            gamegrid.forceLayout();
        }
        Utils.ensureRestoredBottomPadding(gamegrid, gamegrid.cellHeight, gamegrid.bottomMargin);
        debugLog("grid align index=" + gamegrid.currentIndex + " y=" + gamegrid.contentY +
                 " height=" + gamegrid.height + " reserve=" + gamegrid.bottomMargin);
    }

    // La selezione non deve precedere lo scorrimento quando si esce dalla
    // zona utile. Durante la ripetizione elimina l'attesa dell'animazione.
    function moveGridVertically(direction, repeated, silent) {
        var index = gamegrid.currentIndex;
        if (index < 0 || !gamegrid.count) return false;
        var columns = numColumns;
        var row = Math.floor(index / columns);
        var targetRow = row + direction;
        var lastRow = Math.floor((gamegrid.count - 1) / columns);
        if (targetRow < 0) {
            if (!repeated) {
                sfxNav.play();
                collectionControls.focusFilters();
            }
            return false;
        }
        // Non avanzare oltre l'ultima riga, anche se il tasto resta premuto.
        if (targetRow > lastRow) return false;
        var target = Math.min(index + direction * columns, gamegrid.count - 1);
        var item = gamegrid.currentItem;
        var top = item ? item.mapToItem(gamegrid, 0, 0).y +
            direction * gamegrid.cellHeight : -1;
        var usable = Math.max(0, gamegrid.height - gamegrid.bottomMargin);
        var immediate = repeated || !item || top < 0 ||
            top + gamegrid.cellHeight > usable;

        gamegrid.immediateVerticalMove = immediate;
        gamegrid.currentIndex = target;
        if (immediate) {
            // Contain annulla lo scorrimento precedente; la funzione comune
            // tiene conto anche della guida e dell'intero titolo della carta.
            gamegrid.positionViewAtIndex(target, GridView.Contain);
            root.alignCurrentGame();
        }
        gamegrid.immediateVerticalMove = false;
        if (!silent) sfxNav.play();
        debugLog("grid vertical " + index + " -> " + target + " immediate=" + immediate);
        return true;
    }

    Timer {
        id: alignTimer
        property int index: -1
        interval: 260
        repeat: false
        onTriggered: if (gamegrid.activeFocus && gamegrid.currentIndex === index) root.alignCurrentGame()
    }

    // Un solo richiamo differito dopo l'assestamento del modello.
    Timer {
        id: restoreTimer
        // Attende anche l'assestamento dell'altezza della barra (140 ms).
        interval: 200
        repeat: false
        onTriggered: {
            root.restoreLaunchedGame();
        }
    }

    property bool isLeftTriggerPressed: false
    property bool isRightTriggerPressed: false

    // Salta al gruppo alfabetico nel modello effettivamente visualizzato.
    function letterGroupsForView() {
        var titles = [];
        for (var i = 0; i < gamegrid.count; i++) {
            var item = list.currentGame(i);
            titles.push(item ? item.title : "");
        }
        return Utils.letterGroups(titles);
    }

    function goToLetter(gameIndex, letter) {
        if (sortByIndex !== 0 || gameIndex < 0 || gameIndex >= gamegrid.count) return;
        gamegrid.forceActiveFocus();
        gamegrid.currentIndex = gameIndex;
        gamegrid.positionViewAtIndex(gameIndex, GridView.Contain);
        navigationOverlay.showLetter(letter);
        sfxToggle.play();
        root.alignCurrentGame();
    }

    function navigateToNextLetter(modifier) {
        if (isRightTriggerPressed || isLeftTriggerPressed || sortByIndex !== 0 || !gamegrid.count)
            return false;

        var titles = [];
        for (var i = 0; i < gamegrid.count; i++) {
            var game = list.currentGame(i);
            titles.push(game ? game.title : "");
        }
        var next = Utils.nextGroupIndex(titles, gamegrid.currentIndex, modifier);
        if (next < 0) return false;
        gamegrid.currentIndex = next;
        navigationOverlay.showLetter(Utils.titleGroup(titles[next]).toUpperCase());
        gamegrid.forceActiveFocus();
        sfxToggle.play();
        debugLog("grid letter " + Utils.titleGroup(titles[next]) + " index=" + next);
        return true;
    }

    // Il cambio piattaforma aggiorna il modello esistente, senza ricreare la vista.
    function resetCollection() {
        collectionControls.closeLetterPicker();
        restoreTimer.stop();
        alignTimer.stop();
        restoreGridSelection = false;
        if (!root.gridLayoutReady) {
            gamegrid.awaitingBoxModel = true;
            return;
        }
        gamegrid.currentIndex = gamegrid.count ? 0 : -1;
        if (gamegrid.currentIndex >= 0) gamegrid.positionViewAtIndex(0, GridView.Beginning);
    }

    function activateContent() {
        if (!root.gridLayoutReady) {
            gamegrid.forceActiveFocus();
            return;
        }
        if (gamegrid.count) {
            if (gamegrid.currentIndex < 0) gamegrid.currentIndex = 0;
            gamegrid.forceActiveFocus();
            if (restoreGridSelection) restoreTimer.restart();
        } else {
            collectionControls.focusFilters();
        }
    }

    ListCollectionGames { id: list; }

    // Caricamento impostazioni
    property bool showBoxes: settings.GridThumbnail === "Box Art"
    property int numColumns: Math.max(3, Math.min(8, Number(settings.GridColumns) || 3))
    property int titleMargin: settings.HideGridTitles !== "Yes" ? vpx(30) : 0

    // Il modello Box Art viene staccato mentre si risolve la geometria.
    // Il risultato deve appartenere alla collezione corrente.
    readonly property bool gridLayoutReady: !showBoxes ||
        (!!fakebox && fakebox.ready && fakebox.committedCollection === currentCollection)
    onGridLayoutReadyChanged: if (!gridLayoutReady && gamegrid) gamegrid.awaitingBoxModel = true

    GridSpacer {
        id: fakebox
        collection: currentCollection
        samplingEnabled: root.showBoxes
    }

    LetterOverlay { id: navigationOverlay }

    CollectionControls {
        id: collectionControls
        requestLetterGroups: function() { return root.letterGroupsForView(); }
        onLetterChosen: root.goToLetter(gameIndex, letter)
        z: collectionControls.letterOpen ? 50 : 5
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.leftMargin: globalMargin
        anchors.right: parent.right
        anchors.rightMargin: globalMargin

        onPlatformRequested: focusPlatformBar()
        onContentRequested: activateContent()
    }

    Item {
        id: gridContainer

        anchors {
            top: collectionControls.bottom; topMargin: vpx(8)
            left: parent.left; leftMargin: globalMargin
            right: parent.right; rightMargin: globalMargin
            bottom: parent.bottom
        }

        GridView {
            id: gamegrid

            // Nessun trascinamento nativo; tastiera e puntatore usano gli stessi indici.
            interactive: false
            keyNavigationEnabled: true

            PointerTarget {
                parent: gamegrid
                priority: 1
                hoverable: false
                clickable: false
                wheelable: true
                onScrolled: { if (gamegrid.count) { gamegrid.forceActiveFocus(); root.moveGridVertically(direction, true); } }
            }
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            property bool immediateVerticalMove: false

            // Calcolo delle proporzioni delle copertine
            property real cellHeightRatio: fakebox.ratio
            property bool awaitingBoxModel: root.showBoxes
            property real savedCellHeight: {
                if (settings.GridThumbnail == "Tall") {
                    return cellWidth / settings.TallRatio;
                } else if (settings.GridThumbnail == "Square") {
                    return cellWidth;
                } else {
                    return cellWidth * settings.WideRatio;
                }
            }

            Component.onCompleted: {
                currentIndex = count ? Math.max(0, Math.min(storedCollectionGameIndex, count - 1)) : -1;
                if (currentIndex >= 0) positionViewAtIndex(currentIndex, GridView.Contain);
            }

            populate: Transition {
                NumberAnimation { property: "opacity"; from: 0; to: 1.0; duration: 400 }
            }

            anchors {
                top: parent.top; left: parent.left; right: parent.right;
                bottom: parent.bottom
            }
            cellWidth: Math.max(1, width / Math.max(1, numColumns))
            cellHeight: Math.max(1, ((showBoxes) ? cellWidth * cellHeightRatio : savedCellHeight) + titleMargin)
            // Usa tutta la viewport: nessun limite anticipato causato dal gradiente.
            // Solo un piccolo margine terminale protegge il titolo a capsula.
            bottomMargin: helpMargin + vpx(12)
            preferredHighlightBegin: vpx(0)
            preferredHighlightEnd: Math.max(0, height - bottomMargin)
            highlightRangeMode: GridView.ApplyRange
            highlightMoveDuration: immediateVerticalMove || restoreGridSelection || restoreTimer.running || alignTimer.running ? 0 : 200
            highlight: highlightcomponent
            keyNavigationWraps: false
            displayMarginBeginning: cellHeight
            displayMarginEnd: cellHeight

            onActiveFocusChanged: if (activeFocus) root.refreshGridHelp()
            onCurrentIndexChanged: {
                if (alignTimer.running && alignTimer.index !== currentIndex) alignTimer.stop();
                if (currentIndex >= 0 && activeFocus && !restoreGridSelection) storedCollectionGameIndex = currentIndex;
                debugLog("grid index=" + currentIndex + " count=" + count);
            }
            onCountChanged: {
                // Il modello vuoto durante il campionamento non è una lista vuota.
                if (!root.gridLayoutReady) {
                    currentIndex = -1;
                    awaitingBoxModel = true;
                    return;
                }
                if (!count) {
                    currentIndex = -1;
                    // Anche rimuovendo l'ultimo preferito, il focus torna al filtro.
                    if (root.activeFocus && collectionControls && !collectionControls.activeFocus)
                        collectionControls.focusFilters();
                    return;
                }
                if (awaitingBoxModel) {
                    awaitingBoxModel = false;
                    currentIndex = Math.max(0, Math.min(storedCollectionGameIndex, count - 1));
                    forceLayout();
                    positionViewAtIndex(currentIndex, GridView.Contain);
                }
                if (restoreGridSelection) restoreTimer.restart();
                if (currentIndex < 0) currentIndex = 0;
            }
            model: root.gridLayoutReady ? list.games : null
            delegate: (showBoxes) ? boxartdelegate : dynamicDelegate

            Component {
                id: boxartdelegate

                BoxArtGridItem {
                    favoriteColor: theme.focusBorder
                    selected: GridView.isCurrentItem && gamegrid.activeFocus
                    titleViewport: gamegrid
                    showInactiveTitle: settings.HideGridTitles !== "Yes"
                    gameData: modelData

                    width:      GridView.view.cellWidth
                    height:     GridView.view.cellHeight - titleMargin

                    PointerTarget {
                        priority: 10
                        onPointed: { root.pointGame(index); }
                        onClicked: { root.pointGame(index); root.gameActivated(); }
                    }
                    onActivate: {
                        if (selected)
                            gameActivated();
                        else
                            gamegrid.currentIndex = index;
                    }
                    onHighlighted: {
                        gamegrid.currentIndex = index;
                    }
                    Keys.onPressed: { noteKeyboardInput();
                        // Cambia preferito
                        if (api.keys.isDetails(event) && !event.isAutoRepeat) {
                            event.accepted = true;
                            sfxToggle.play();
                            modelData.favorite = !modelData.favorite;
                        }
                    }

                }
            }

            Component {
                id: dynamicDelegate

                DynamicGridItem {
                    favoriteColor: theme.focusBorder
                    id: dynamicdelegatecontainer

                    selected: GridView.isCurrentItem && gamegrid.activeFocus
                    titleViewport: gamegrid
                    showInactiveTitle: settings.HideGridTitles !== "Yes"
                    previewPlaying: selected && !!gamegrid.highlightItem && gamegrid.highlightItem.previewPlaying

                    width:      GridView.view.cellWidth
                    height:     GridView.view.cellHeight - titleMargin

                    PointerTarget {
                        priority: 10
                        onPointed: { root.pointGame(index); }
                        onClicked: { root.pointGame(index); root.gameActivated(); }
                    }
                    onActivated: {
                        if (selected)
                            gameActivated();
                        else
                            gamegrid.currentIndex = index;
                    }
                    onHighlighted: {
                        gamegrid.currentIndex = index;
                    }
                    Keys.onPressed: { noteKeyboardInput();
                        // Cambia preferito
                        if (api.keys.isDetails(event) && !event.isAutoRepeat) {
                            event.accepted = true;
                            sfxToggle.play();
                            modelData.favorite = !modelData.favorite;
                        }
                    }
                }
            }

            Component {
                id: highlightcomponent

                ItemHighlight {
                    previewContext: "grid"
                    width: gamegrid.cellWidth
                    height: Math.max(1, gamegrid.cellHeight - titleMargin)
                    game: list.currentGame(gamegrid.currentIndex)
                    selected: gamegrid.activeFocus
                    // Il player deve stare sopra la sfumatura e sotto la carta corrente.
                    z: selected ? 9 : 0
                    boxArt: showBoxes
                }
            }

            // Navigazione esplicita con effetto sonoro
            Keys.onUpPressed: { noteVerticalNavigation(-1, event.isAutoRepeat);
                event.accepted = true;
                root.moveGridVertically(-1, event.isAutoRepeat);
            }
            Keys.onDownPressed: { noteVerticalNavigation(1, event.isAutoRepeat);
                event.accepted = true;
                root.moveGridVertically(1, event.isAutoRepeat);
            }
            Keys.onLeftPressed: { noteKeyboardInput(); debugLog("grid move left from " + currentIndex); sfxNav.play(); moveCurrentIndexLeft() }
            Keys.onRightPressed: { noteKeyboardInput(); debugLog("grid move right from " + currentIndex); sfxNav.play(); moveCurrentIndexRight() }
        }

    }

    EmptyCollection {
        anchors.top: gridContainer.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.bottomMargin: helpMargin
        visible: root.gridLayoutReady && gamegrid.count === 0
        favoritesOnly: showFavs
        sourceCount: list.sourceCount
        z: 3
    }

    PointerScrollBar {
        view: gamegrid
        x: vpx(4)
        y: gridContainer.y
        width: Math.max(vpx(12), globalMargin - vpx(8))
        height: Math.max(0, gridContainer.height - helpMargin)
    }

    // I gradienti appartengono alla griglia, non al livello globale sopra il focus.
    GridScrollFade {
        view: gamegrid
        // Il residuo della riga tagliata limita la sfumatura: la riga
        // successiva, se interamente visibile, non viene mai oscurata.
        readonly property real remaining: Utils.gridClippedRowRemaining(
            gamegrid.contentY, gamegrid.originY, gamegrid.cellHeight, vpx(2))
        animateTopFade: false
        topFadeEnabled: remaining > 0
        topFadeHeight: Math.min(vpx(72), remaining)
        topFadeStrength: Math.min(1, remaining / Math.max(1, vpx(12)))
        viewport: Qt.rect(gridContainer.x + gamegrid.x,
                          gridContainer.y + gamegrid.y,
                          gamegrid.width, gamegrid.height)
        z: 2
    }

    Keys.onReleased: { noteKeyboardInput();
        // Scorri in avanti
        if (api.keys.isPageDown(event) && !event.isAutoRepeat) {
            event.accepted = true;
            isRightTriggerPressed = false;
            return;
        }

        // Scorri indietro
        if (api.keys.isPageUp(event) && !event.isAutoRepeat) {
            event.accepted = true;
            isLeftTriggerPressed = false;
            return;
        }
    }

    Keys.onPressed: { noteKeyboardInput();
        // Conferma
        if (api.keys.isAccept(event)) {
            event.accepted = true;
            if (event.isAutoRepeat) return;
            if (gamegrid.activeFocus) {
                gameActivated();
            } else {
                activateContent();
            }
            return;
        }

        // Indietro
        if (api.keys.isCancel(event) && !event.isAutoRepeat) {
            event.accepted = true;
            if (gamegrid.activeFocus) {
                sfxBack.play();
                collectionControls.focusFilters();
            } else backToPlatformBar();
            return;
        }

        // Dettagli
        if (gamegrid.activeFocus && api.keys.isFilters(event) && !event.isAutoRepeat) {
            event.accepted = true;
            sfxToggle.play();
            gamegrid.currentIndex = gamegrid.count ? 0 : -1;
            cycleSort();
            // Mantiene la struttura dei modelli, aggiorna soltanto il testo.
            root.refreshGridHelp();
            if (sortByIndex == 3) {
                orderBy = Qt.DescendingOrder;
            } else {
                orderBy = Qt.AscendingOrder;
            }
            return;
        }

        // Scorri in avanti
        if (api.keys.isPageDown(event) && !event.isAutoRepeat) {
            event.accepted = true;
            isRightTriggerPressed = navigateToNextLetter(+1) ? true : isRightTriggerPressed;
            return;
        }

        // Scorri indietro
        if (api.keys.isPageUp(event) && !event.isAutoRepeat) {
            event.accepted = true;
            isLeftTriggerPressed = navigateToNextLetter(-1) ? true : isLeftTriggerPressed;
            return;
        }

        // Collezione successiva
        if (api.keys.isNextPage(event) && !event.isAutoRepeat) {
            event.accepted = true;
            if (!api.collections.count) return;
            if (currentCollectionIndex < api.collections.count-1)
                currentCollectionIndex++;
            else
                currentCollectionIndex = 0;

            resetCollection();
            sfxToggle.play();
            return;
        }

        // Collezione precedente
        if (api.keys.isPrevPage(event) && !event.isAutoRepeat) {
            event.accepted = true;
            if (!api.collections.count) return;
            if (currentCollectionIndex > 0)
                currentCollectionIndex--;
            else
                currentCollectionIndex = api.collections.count-1;

            resetCollection();
            sfxToggle.play();
            return;
        }
    }

    // Pulsanti della barra comandi
    ListModel {
        id: gridviewHelpModel

        ListElement {
            name: "Back"
            button: "cancel"
        }
        ListElement {
            name: "Toggle favorite"
            button: "details"
        }
        ListElement {
            name: "Filters"
            button: "filters"
        }
        ListElement {
            name: "View details"
            button: "accept"
        }
    }

    ListModel {
        id: titlegridviewHelpModel

        ListElement {
            name: "Back"
            button: "cancel"
        }
        ListElement {
            name: "Toggle favorite"
            button: "details"
        }
        ListElement {
            name: "Filters"
            button: "filters"
        }
        ListElement {
            name: "View details"
            button: "accept"
        }
        ListElement {
            name: "Previous letter"
            button: "pageUp"
        }
        ListElement {
            name: "Next letter"
            button: "pageDown"
        }
    }

    onActiveFocusChanged: {
        if (activeFocus) {
            refreshGridHelp();
            if (gamegrid.count) gamegrid.focus = true;
        }
    }
}
