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

    // Definizione delle liste personalizzate
    ListAllGames    { id: listNone;        max: 0 }
    ListAllGames    { id: listAllGames;    max: settings.ShowcaseColumns }
    ListFavorites   { id: listFavorites;   max: settings.ShowcaseColumns }
    ListLastPlayed  { id: listLastPlayed;  max: settings.ShowcaseColumns }
    ListMostPlayed  { id: listMostPlayed;  max: settings.ShowcaseColumns }
    ListRecommended { id: listRecommended; randomIndices: homeSessionIndices }
    ListPublisher   { id: listPublisher;   max: settings.ShowcaseColumns; publisher: randoPub }
    ListGenre       { id: listGenre;       max: settings.ShowcaseColumns; genre: randoGenre }

    property var collection1: getCollection(settings.ShowcaseCollection1, settings.ShowcaseCollection1_Thumbnail)
    property var collection2: getCollection(settings.ShowcaseCollection2, settings.ShowcaseCollection2_Thumbnail)
    property var collection3: getCollection(settings.ShowcaseCollection3, settings.ShowcaseCollection3_Thumbnail)
    property var collection4: getCollection(settings.ShowcaseCollection4, settings.ShowcaseCollection4_Thumbnail)
    property var collection5: getCollection(settings.ShowcaseCollection5, settings.ShowcaseCollection5_Thumbnail)

    function getCollection(collectionName, collectionThumbnail) {
        var collection = {
            enabled: true,
        };

        var width = root.width - globalMargin * 2;

        switch (collectionThumbnail) {
            case "Square":
                collection.itemWidth = (width / 6.0);
                collection.itemHeight = collection.itemWidth;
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

        switch (collectionName) {
            case "Favorites":
                collection.collectionModel = listFavorites;
                break;
            case "Recently Played":
                collection.collectionModel = listLastPlayed;
                break;
            case "Most Played":
                collection.collectionModel = listMostPlayed;
                break;
            case "Recommended":
                collection.collectionModel = listRecommended;
                break;
            case "Top by Publisher":
                collection.collectionModel = listPublisher;
                break;
            case "Top by Genre":
                collection.collectionModel = listGenre;
                break;
            case "None":
                collection.enabled = false;
                collection.height = 0;

                collection.collectionModel = listNone;
                break;
            default:
                collection.collectionModel = listAllGames;
                break;
        }

        collection.title = collection.collectionModel.collection.name;
        return collection;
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
            id: list1
            property bool selected: ListView.isCurrentItem
            property var currentList: list1
            property var collection: collection1

            enabled: collection.enabled && collection.collectionModel.games.count > 0
            visible: enabled
            height: enabled ? collection.height : 0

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
            id: list2
            property bool selected: ListView.isCurrentItem
            property var currentList: list2
            property var collection: collection2

            enabled: collection.enabled && collection.collectionModel.games.count > 0
            visible: enabled
            height: enabled ? collection.height : 0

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
            id: list3
            property bool selected: ListView.isCurrentItem
            property var currentList: list3
            property var collection: collection3

            enabled: collection.enabled && collection.collectionModel.games.count > 0
            visible: enabled
            height: enabled ? collection.height : 0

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
            id: list4
            property bool selected: ListView.isCurrentItem
            property var currentList: list4
            property var collection: collection4

            enabled: collection.enabled && collection.collectionModel.games.count > 0
            visible: enabled
            height: enabled ? collection.height : 0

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
            id: list5
            property bool selected: ListView.isCurrentItem
            property var currentList: list5
            property var collection: collection5

            enabled: collection.enabled && collection.collectionModel.games.count > 0
            visible: enabled
            height: enabled ? collection.height : 0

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
            onScrolled: { mainList.forceActiveFocus(); mainList.moveEnabled(direction); }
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

        Keys.onUpPressed: { noteKeyboardInput();
            sfxNav.play();
            if (!moveEnabled(-1)) focusPlatformBar();
        }
        Keys.onDownPressed: { noteKeyboardInput(); sfxNav.play(); moveEnabled(1); }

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

    // Al ritorno da qualsiasi schermata (anche Settings), verifica sempre
    // la geometria corrente: l'identità selezionata può essere già corretta.
    function activateContent() {
        restoreLaunchedHomeGame();
        if (!(mainList.currentItem && mainList.currentItem.enabled)) {
            mainList.currentIndex = -1;
            if (!mainList.moveEnabled(1)) {
                focusPlatformBar();
                return;
            }
        }
        mainList.forceActiveFocus();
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
            name: "Select game"
            button: "accept"
        }
    }

    onActiveFocusChanged: {
        if (activeFocus)
            currentHelpbarModel = gridviewHelpModel;
    }

}
