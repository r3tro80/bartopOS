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
import QtQml.Models 2.10
import "../Global"
import "../GridView"
import "../Lists"
import "../utils.js" as Utils

FocusScope {
    id: root
    readonly property string acceptHelpLabel: settings.HomeGameAction === "Launch game" ? "Launch" : "View details"
    onAcceptHelpLabelChanged: if (activeFocus) refreshHomeHelp()

    // La viewport comincia sotto la barra sistemi, anche quando questa
    // cambia altezza. Il gestore comune ricava da qui entrambe le zone.
    readonly property alias edgeScrollViewport: mainList
    readonly property bool edgeScrollAllowed: list1.enabled || list2.enabled ||
        list3.enabled || list4.enabled || list5.enabled

    // Come con il gamepad, prima entra nella raccolta corrente, poi
    // avanza tra le sole raccolte disponibili. Ai limiti non passa alla barra.
    function edgeScrollStep(direction) {
        if (!edgeScrollAllowed || (direction !== -1 && direction !== 1)) return false;
        if (!mainList.activeFocus || restoreHomeSelection) {
            activateContent();
            return mainList.activeFocus;
        }
        if (!mainList.moveEnabled(direction)) return false;
        return focusSelectedRow();
    }

    function refreshHomeHelp() {
        if (!gridviewHelpModel || gridviewHelpModel.count < 3) return;
        if (gridviewHelpModel.get(2).name !== acceptHelpLabel)
            gridviewHelpModel.setProperty(2, "name", acceptHelpLabel);
        currentHelpbarModel = gridviewHelpModel;
    }

    // Definizione delle liste personalizzate
    ListAllGames    { id: listNone;        max: 0 }
    ListAllGames    { id: listAllGames;    max: homeMaxCount }
    ListFavorites   { id: listFavorites;   max: homeMaxCount }
    ListLastPlayed  { id: listLastPlayed;  max: homeMaxCount }
    ListMostPlayed  { id: listMostPlayed;  max: homeMaxCount }
    ListRecommended { id: listRecommended; randomIndices: homeSessionIndices }
    ListPublisher   { id: listPublisher;   max: homeMaxCount; publisher: randoPub }
    ListGenre       { id: listGenre;       max: homeMaxCount; genre: randoGenre }

    HomeCollectionModel {
        id: slot1
        sourceList: root.sourceListFor(settings.ShowcaseCollection1)
        limit: Number(settings.ShowcaseCollection1_Count)
    }
    property var collection1: getCollection(slot1, settings.ShowcaseCollection1_Thumbnail, settings.ShowcaseCollection1_Enabled === "Yes")
    HomeCollectionModel {
        id: slot2
        sourceList: root.sourceListFor(settings.ShowcaseCollection2)
        limit: Number(settings.ShowcaseCollection2_Count)
    }
    property var collection2: getCollection(slot2, settings.ShowcaseCollection2_Thumbnail, settings.ShowcaseCollection2_Enabled === "Yes")
    HomeCollectionModel {
        id: slot3
        sourceList: root.sourceListFor(settings.ShowcaseCollection3)
        limit: Number(settings.ShowcaseCollection3_Count)
    }
    property var collection3: getCollection(slot3, settings.ShowcaseCollection3_Thumbnail, settings.ShowcaseCollection3_Enabled === "Yes")
    HomeCollectionModel {
        id: slot4
        sourceList: root.sourceListFor(settings.ShowcaseCollection4)
        limit: Number(settings.ShowcaseCollection4_Count)
    }
    property var collection4: getCollection(slot4, settings.ShowcaseCollection4_Thumbnail, settings.ShowcaseCollection4_Enabled === "Yes")
    HomeCollectionModel {
        id: slot5
        sourceList: root.sourceListFor(settings.ShowcaseCollection5)
        limit: Number(settings.ShowcaseCollection5_Count)
    }
    property var collection5: getCollection(slot5, settings.ShowcaseCollection5_Thumbnail, settings.ShowcaseCollection5_Enabled === "Yes")

    function getCollection(model, collectionThumbnail, enabled) {
        var collection = {
            enabled: enabled,
            boxArt: collectionThumbnail === "Box Art",
        };

        var width = root.width - globalMargin * 2;

        switch (collectionThumbnail) {
            case "Square":
                collection.itemWidth = (width / 6.0);
                collection.itemHeight = collection.itemWidth;
                break;
            case "Box Art":
                collection.itemWidth = (width / 6.0);
                collection.itemHeight = collection.itemWidth / settings.TallRatio;
                break;
            case "Tall":
                collection.itemWidth = (width / 8.0);
                collection.itemHeight = collection.itemWidth / settings.TallRatio;
                break;
            case "Wide":
            default:
                collection.itemWidth = (width / 4.0);
                collection.itemHeight = collection.itemWidth * settings.WideRatio;
                break;

        }

        collection.height = collection.itemHeight + vpx(settings.HideHomeTitles === "Yes" ? 20 : 40) + globalMargin + mouseScrollSpace

        collection.collectionModel = model;
        collection.title = model.collection.name;
        return collection;
    }

    // Un proxy per slot permette anche due raccolte dello stesso tipo con limiti diversi.
    function sourceListFor(collectionName) {
        switch (collectionName) {
            case "Favorites": return listFavorites;
            case "Recently Played": return listLastPlayed;
            case "Most Played": return listMostPlayed;
            case "Recommended": return listRecommended;
            case "Top by Publisher": return listPublisher;
            case "Top by Genre": return listGenre;
            case "None": return listNone;
            default: return listAllGames;
        }
    }

    property string randoPub: homeSession ? homeSession.publisher : ""
    property string randoGenre: homeSession ? homeSession.genre : ""

    function storeIndices(secondary) {
        storedHomePrimaryIndex = mainList.currentIndex >= 0 ? mainList.currentIndex + 1 : 0;
        if (secondary !== undefined && secondary >= 0)
            storedHomeSecondaryIndex = secondary;
    }

    Component.onDestruction: storeIndices();

    anchors.fill: parent

    // Modello degli elementi della lista
    ObjectModel {
        id: mainModel

        HorizontalCollection {
            homeContext: true
            id: list1
            property bool selected: ListView.isCurrentItem
            property var currentList: list1
            property var collection: collection1

            enabled: collection.enabled && collection.collectionModel.games.count > 0
            visible: enabled
            height: enabled ? collection.height : 0

            boxArt: collection.boxArt
            itemWidth: collection.itemWidth
            itemHeight: collection.itemHeight
            showInactiveTitles: settings.HideHomeTitles !== "Yes"
            launchOnSelect: settings.HomeGameAction === "Launch game"

            title: collection.title
            collectionModel: collection.collectionModel

            focus: selected
            // Ogni raccolta usa il gradiente interno, senza variazioni di
            // intensità al cambio del focus.
            verticalFadeView: mainList
            verticalFadeActive: selected && mainList.activeFocus
            verticalFadeFooterInset: 0
            z: verticalFadeActive ? 10 : 1
            width: root.width - globalMargin * 2
            x: globalMargin - vpx(8)

            savedIndex: (storedHomePrimaryIndex === currentList.ObjectModel.index + 1) ? storedHomeSecondaryIndex : 0

            onActivateSelected: root.storeIndices(currentIndex);
            onActivate: { if (!selected) { mainList.currentIndex = currentList.ObjectModel.index; } }
            onListHighlighted: { sfxNav.play(); mainList.currentIndex = currentList.ObjectModel.index; }
        }

        HorizontalCollection {
            homeContext: true
            id: list2
            property bool selected: ListView.isCurrentItem
            property var currentList: list2
            property var collection: collection2

            enabled: collection.enabled && collection.collectionModel.games.count > 0
            visible: enabled
            height: enabled ? collection.height : 0

            boxArt: collection.boxArt
            itemWidth: collection.itemWidth
            itemHeight: collection.itemHeight
            showInactiveTitles: settings.HideHomeTitles !== "Yes"
            launchOnSelect: settings.HomeGameAction === "Launch game"

            title: collection.title
            collectionModel: collection.collectionModel

            focus: selected
            // Ogni raccolta usa il gradiente interno, senza variazioni di
            // intensità al cambio del focus.
            verticalFadeView: mainList
            verticalFadeActive: selected && mainList.activeFocus
            verticalFadeFooterInset: 0
            z: verticalFadeActive ? 10 : 1
            width: root.width - globalMargin * 2
            x: globalMargin - vpx(8)

            savedIndex: (storedHomePrimaryIndex === currentList.ObjectModel.index + 1) ? storedHomeSecondaryIndex : 0

            onActivateSelected: root.storeIndices(currentIndex);
            onActivate: { if (!selected) { mainList.currentIndex = currentList.ObjectModel.index; } }
            onListHighlighted: { sfxNav.play(); mainList.currentIndex = currentList.ObjectModel.index; }
        }

        HorizontalCollection {
            homeContext: true
            id: list3
            property bool selected: ListView.isCurrentItem
            property var currentList: list3
            property var collection: collection3

            enabled: collection.enabled && collection.collectionModel.games.count > 0
            visible: enabled
            height: enabled ? collection.height : 0

            boxArt: collection.boxArt
            itemWidth: collection.itemWidth
            itemHeight: collection.itemHeight
            showInactiveTitles: settings.HideHomeTitles !== "Yes"
            launchOnSelect: settings.HomeGameAction === "Launch game"

            title: collection.title
            collectionModel: collection.collectionModel

            focus: selected
            // Ogni raccolta usa il gradiente interno, senza variazioni di
            // intensità al cambio del focus.
            verticalFadeView: mainList
            verticalFadeActive: selected && mainList.activeFocus
            verticalFadeFooterInset: 0
            z: verticalFadeActive ? 10 : 1
            width: root.width - globalMargin * 2
            x: globalMargin - vpx(8)

            savedIndex: (storedHomePrimaryIndex === currentList.ObjectModel.index + 1) ? storedHomeSecondaryIndex : 0

            onActivateSelected: root.storeIndices(currentIndex);
            onActivate: { if (!selected) { mainList.currentIndex = currentList.ObjectModel.index; } }
            onListHighlighted: { sfxNav.play(); mainList.currentIndex = currentList.ObjectModel.index; }
        }

        HorizontalCollection {
            homeContext: true
            id: list4
            property bool selected: ListView.isCurrentItem
            property var currentList: list4
            property var collection: collection4

            enabled: collection.enabled && collection.collectionModel.games.count > 0
            visible: enabled
            height: enabled ? collection.height : 0

            boxArt: collection.boxArt
            itemWidth: collection.itemWidth
            itemHeight: collection.itemHeight
            showInactiveTitles: settings.HideHomeTitles !== "Yes"
            launchOnSelect: settings.HomeGameAction === "Launch game"

            title: collection.title
            collectionModel: collection.collectionModel

            focus: selected
            // Ogni raccolta usa il gradiente interno, senza variazioni di
            // intensità al cambio del focus.
            verticalFadeView: mainList
            verticalFadeActive: selected && mainList.activeFocus
            verticalFadeFooterInset: 0
            z: verticalFadeActive ? 10 : 1
            width: root.width - globalMargin * 2
            x: globalMargin - vpx(8)

            savedIndex: (storedHomePrimaryIndex === currentList.ObjectModel.index + 1) ? storedHomeSecondaryIndex : 0

            onActivateSelected: root.storeIndices(currentIndex);
            onActivate: { if (!selected) { mainList.currentIndex = currentList.ObjectModel.index; } }
            onListHighlighted: { sfxNav.play(); mainList.currentIndex = currentList.ObjectModel.index; }
        }

        HorizontalCollection {
            homeContext: true
            id: list5
            property bool selected: ListView.isCurrentItem
            property var currentList: list5
            property var collection: collection5

            enabled: collection.enabled && collection.collectionModel.games.count > 0
            visible: enabled
            height: enabled ? collection.height : 0

            boxArt: collection.boxArt
            itemWidth: collection.itemWidth
            itemHeight: collection.itemHeight
            showInactiveTitles: settings.HideHomeTitles !== "Yes"
            launchOnSelect: settings.HomeGameAction === "Launch game"

            title: collection.title
            collectionModel: collection.collectionModel

            focus: selected
            // Ogni raccolta usa il gradiente interno, senza variazioni di
            // intensità al cambio del focus.
            verticalFadeView: mainList
            verticalFadeActive: selected && mainList.activeFocus
            verticalFadeFooterInset: 0
            z: verticalFadeActive ? 10 : 1
            width: root.width - globalMargin * 2
            x: globalMargin - vpx(8)

            savedIndex: (storedHomePrimaryIndex === currentList.ObjectModel.index + 1) ? storedHomeSecondaryIndex : 0

            onActivateSelected: root.storeIndices(currentIndex);
            onActivate: { if (!selected) { mainList.currentIndex = currentList.ObjectModel.index; } }
            onListHighlighted: { sfxNav.play(); mainList.currentIndex = currentList.ObjectModel.index; }
        }

    }

    ListView {
        id: mainList

        // Nessun trascinamento nativo; tastiera e puntatore usano gli stessi indici.
        interactive: false
        keyNavigationEnabled: true

        PointerTarget {
            parent: mainList
            priority: 1
            hoverable: false
            clickable: false
            wheelable: true
            onScrolled: { mainList.moveEnabled(direction); root.focusSelectedRow(); }
        }

        anchors.fill: parent
        model: mainModel
        focus: true
        highlightMoveDuration: restoreHomeSelection || homeRestore.running ? 0 : 200
        highlightRangeMode: ListView.ApplyRange
        // La sfumatura non limita più la zona di navigazione. Mantiene
        // solo un piccolo margine per il bordo e il titolo dell'ultima carta.
        bottomMargin: helpMargin + vpx(12)
        preferredHighlightBegin: vpx(0)
        preferredHighlightEnd: Math.max(0, height - bottomMargin)
        snapMode: ListView.NoSnap
        keyNavigationWraps: false
        currentIndex: count ? Math.max(0, Math.min(count - 1, storedHomePrimaryIndex - 1)) : -1
        clip: true

        cacheBuffer: vpx(200)

        // Salta le raccolte vuote; dalla prima riga torna alla barra.
        function moveEnabled(direction) {
            for (var index = currentIndex + direction; index >= 0 && index < count; index += direction) {
                if (mainModel.get(index).enabled) {
                    currentIndex = index;
                    return true;
                }
            }
            return false;
        }

        Keys.onUpPressed: { noteVerticalNavigation(-1, event.isAutoRepeat);
            sfxNav.play();
            if (!moveEnabled(-1)) focusPlatformBar();
            else root.focusSelectedRow();
        }
        Keys.onDownPressed: { noteVerticalNavigation(1, event.isAutoRepeat); sfxNav.play(); if (moveEnabled(1)) root.focusSelectedRow(); }

    }

    // La Home rimane navigabile anche quando tutti gli slot sono vuoti o disattivati.
    Text {
        anchors.centerIn: parent
        visible: !list1.enabled && !list2.enabled && !list3.enabled && !list4.enabled && !list5.enabled
        text: !collection1.enabled && !collection2.enabled && !collection3.enabled &&
            !collection4.enabled && !collection5.enabled ? "No Home collections enabled" : "No games available"
        color: theme.text
        font.family: subtitleFont.name
        font.pixelSize: vpx(24)
        opacity: 0.55
    }

    PointerScrollBar {
        view: mainList
        x: vpx(4)
        y: mainList.y
        width: Math.max(vpx(12), globalMargin - vpx(8))
        height: Math.max(0, mainList.height - helpMargin)
    }

    // Al rientro la raccolta Recently Played può essere riordinata:
    // cerca il gioco una sola volta nella riga prima di dare il focus.
    function restoreLaunchedHomeGame() {
        if (!restoreHomeSelection) return false;
        restoreHomeSelection = false;
        var row = mainList.currentItem;
        if (!row || !row.enabled || !row.collectionModel) return false;
        var count = row.collectionModel.games.count;
        var identity = restoreGameIdentity || Utils.gameIdentity(currentGame);
        var index = Utils.findGameIndex(count, function(i) {
            return row.collectionModel.currentGame(i);
        }, identity, storedHomeSecondaryIndex);
        if (index >= 0) {
            storedHomeSecondaryIndex = index;
            row.savedIndex = index;
            row.currentIndex = index;
            debugLog("home restored index=" + index + " title=" + row.collectionModel.currentGame(index).title);
            return true;
        }
        // Se la raccolta è cambiata, mantieni un indice valido.
        row.savedIndex = Math.max(0, Math.min(row.savedIndex, count - 1));
        row.currentIndex = row.savedIndex;
        return count > 0;
    }

    // Riallinea la raccolta alla viewport e al margine guida corrente.
    // Se è cambiato soltanto il gioco, non interrompe lo scroll orizzontale.
    function positionRestoredHomeGame(verticalOnly) {
        mainList.cancelFlick();
        mainList.forceLayout();
        var row = mainList.currentItem;
        if (!row || !row.enabled || row.currentIndex < 0) return;
        if (!verticalOnly) {
            row.collectionList.forceLayout();
            row.collectionList.positionViewAtIndex(row.currentIndex, ListView.Contain);
        }
        mainList.positionViewAtIndex(mainList.currentIndex, ListView.Contain);
        Utils.ensureRestoredBottomPadding(mainList, row.height, mainList.bottomMargin);
        debugLog("home align row=" + mainList.currentIndex + " y=" + mainList.contentY +
                 " height=" + mainList.height + " reserve=" + mainList.bottomMargin);
    }

    // L'indice della riga e il suo focus orizzontale sono sincronizzati
    // esplicitamente; non ci si affida alla catena di focus implicita.
    function focusSelectedRow() {
        var row = mainList.currentIndex >= 0 && mainList.currentIndex < mainModel.count ?
            mainModel.get(mainList.currentIndex) : null;
        return !!row && row.enabled && row.focusCurrentGame();
    }

    // Al ritorno da qualsiasi schermata (anche Settings), verifica sempre
    // la geometria corrente: l'identità selezionata può essere già corretta.
    function activateContent() {
        restoreLaunchedHomeGame();
        var row = mainList.currentIndex >= 0 && mainList.currentIndex < mainModel.count ?
            mainModel.get(mainList.currentIndex) : null;
        if (!row || !row.enabled) {
            mainList.currentIndex = -1;
            if (!mainList.moveEnabled(1)) {
                focusPlatformBar();
                return;
            }
        }
        if (!focusSelectedRow()) {
            focusPlatformBar();
            return;
        }
        positionRestoredHomeGame();
        if (mainList.currentItem) {
            homeRestore.rowIndex = mainList.currentIndex;
            homeRestore.gameIndex = mainList.currentItem.currentIndex;
            homeRestore.restart();
        }
    }

    // Una sola verifica dopo l'animazione della barra. Se il giocatore
    // naviga in orizzontale nella stessa raccolta, corregge solo l'altezza.
    function finishHomeAlignment() {
        if (mainList.activeFocus && mainList.currentIndex === homeRestore.rowIndex &&
                mainList.currentItem)
            positionRestoredHomeGame(mainList.currentItem.currentIndex !== homeRestore.gameIndex);
    }

    Timer {
        id: homeRestore
        property int rowIndex: -1
        property int gameIndex: -1
        interval: 260
        repeat: false
        onTriggered: root.finishHomeAlignment()
    }

    // Stesso gradiente della griglia, dietro le raccolte; ognuna ha il
    // proprio piano sopra le carte inattive.
    GridScrollFade {
        view: mainList
        viewport: Qt.rect(mainList.x, mainList.y, mainList.width, mainList.height)
        layerZ: 5
        protectedRow: mainList.activeFocus ? mainList.currentItem : null
        z: 2
    }

    // Gestione globale dei comandi
    Keys.onPressed: { noteKeyboardInput();
        if (api.keys.isCancel(event) && !event.isAutoRepeat) {
            event.accepted = true;
            focusPlatformBar();
            return;
        }
        // Impostazioni
        if (api.keys.isFilters(event) && !event.isAutoRepeat) {
            event.accepted = true;
            settingsScreen();
        }
    }

    // Pulsanti della barra comandi
    ListModel {
        id: gridviewHelpModel

        ListElement { name: "Back"; button: "cancel" }
        ListElement {
            name: "Settings"
            button: "filters"
        }
        ListElement {
            name: "View details"
            button: "accept"
        }
    }

    onActiveFocusChanged: if (activeFocus) refreshHomeHelp()

}
