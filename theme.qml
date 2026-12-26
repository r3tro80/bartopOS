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

import QtQuick 2.12
import QtMultimedia 5.9
import "VerticalList"
import "GridView"
import "WheelView"
import "Global"
import "GameDetails"
import "ShowcaseView"
import "Settings"
import "utils.js" as Utils

FocusScope {
    id: root

    FontLoader { id: titleFont; source: "assets/fonts/SourceSansPro-Bold.ttf" }
    FontLoader { id: subtitleFont; source: "assets/fonts/OpenSans-Bold.ttf" }
    FontLoader { id: bodyFont; source: "assets/fonts/OpenSans-Semibold.ttf" }

    // Caricamento impostazioni
    property var settings: readSettings()

    // Le chiavi nuove non sovrascrivono quelle della Beta 12: migrazione al primo salvataggio.
    function preference(name, fallback) {
        return api.memory.has(name) ? api.memory.get(name) : fallback;
    }

    // Migra i colori precedenti senza azzerare le altre preferenze.
    function beta14ThemeColor() {
        var old = preference("Theme color", "Blue");
        var migrated = {Gray: "Blue", Green: "Miami", Red: "Inferno", Yellow: "Amber"};
        if (migrated.hasOwnProperty(old)) return migrated[old];
        return ["Blue", "Porcelain", "Amber", "Outrun", "Miami", "Inferno", "Electric"].indexOf(old) >= 0 ? old : "Blue";
    }

    // Mantiene le preferenze esistenti: Crosshair diventa il nuovo Lightgun.
    function mousePointerPreference() {
        var old = preference("Mouse pointer", "Arrow");
        if (old === "Crosshair") return "Lightgun";
        return ["Arrow", "Lightgun", "Arcade", "Pixel", "Cartoon"].indexOf(old) >= 0 ? old : "Arrow";
    }

    // Unico resolver di valori, default e migrazione: le preferenze non
    // riconosciute non raggiungono il layout o il selettore. Nessuna scrittura
    // automatica e nessuna dipendenza dagli indici legacy del menu.
    function beta13Preference(name) {
        if (name === "Theme color") return beta14ThemeColor();
        if (name === "Mouse pointer") return mousePointerPreference();
        var defaults = {
            "Enable mouse": "Yes",
            "Settings layout": "Sidebar",
            "Home allow video thumbnails": "Yes",
            "Home play video thumbnail audio": "No",
            "Home hide logo on video": "No",
            "Grid allow video thumbnails": "Yes",
            "Grid play video thumbnail audio": "No",
            "Grid hide logo on video": "No",
            "Wheel video preview audio": "No",
            "Game View": "Grid",
            "Grid Thumbnail": "Wide",
            "Number of columns": "4",
            "Game details background": "Screenshot",
            "Game details view": "Details",
            "List density": "Normal",
            "List title alignment": "Left",
            "List width": "40%",
            "List game view": "Details",
            "List background": "Screenshot",
            "List show scanlines": "Yes",
            "Wheel position": "Right",
            "Wheel size": "Medium",
            "Wheel background": "None",
            "Wheel highlight type": "Oval glow",
            "Wheel show scanlines": "No",
            "Wheel show media": "Yes",
            "Wheel show description": "Yes",
            "On game select": "Show details",
            "Home on game select": "Show details",
            "List show media": "Yes",
            "Game details show media": "Yes",
            "Show related games": "Yes",
            "Hide button help": "No",
            "Help buttons style": "Gamepad",
            "Hide titles in Home": "No",
            "Hide titles in Grid View": "No",
            "Animate highlight": "Yes",
            "Show launch loading": "Yes",
            "Video preview audio": "No",
            "Show scanlines": "Yes",
            "Number of games showcased": "20",
            "Collection 1": "Recently Played",
            "Collection 1 - Thumbnail": "Wide",
            "Collection 2": "Favorites",
            "Collection 2 - Thumbnail": "Wide",
            "Collection 3": "Recommended",
            "Collection 3 - Thumbnail": "Tall",
            "Collection 4": "Top by Genre",
            "Collection 4 - Thumbnail": "Square",
            "Collection 5": "Top by Publisher",
            "Collection 5 - Thumbnail": "Square",
            "Wide - Ratio": "0.64",
            "Tall - Ratio": "0.66",
            "Debug mode": "No"
        };

        var slot = /^Collection ([1-5]) - (Enabled|Count)$/.exec(name);
        if (slot) {
            if (slot[2] === "Enabled") {
                var oldEnabled = preference("Collection " + slot[1], "") === "None" ? "No" : "Yes";
                var enabled = preference(name, oldEnabled);
                return enabled === "Yes" || enabled === "No" ? enabled : "Yes";
            }
            var rawCount = preference(name, preference("Number of games showcased", "20"));
            var count = typeof rawCount === "number" || (typeof rawCount === "string" && rawCount.trim() !== "") ?
                Number(rawCount) : NaN;
            return String(isFinite(count) ? Math.max(1, Math.min(50, Math.round(count))) : 20);
        }
        // Le chiavi dismesse (es. Wheel on game select) non sono più lette.
        if (!defaults.hasOwnProperty(name)) return undefined;
        var fallback = defaults[name];
        var value = fallback;
        var videoLegacy = {
            "Home allow video thumbnails": "Allow video thumbnails",
            "Home play video thumbnail audio": "Play video thumbnail audio",
            "Home hide logo on video": "Hide logo when thumbnail video plays",
            "Grid allow video thumbnails": "Allow video thumbnails",
            "Grid play video thumbnail audio": "Play video thumbnail audio",
            "Grid hide logo on video": "Hide logo when thumbnail video plays",
            "Wheel video preview audio": "Play video thumbnail audio"
        };
        if (api.memory.has(name)) {
            value = api.memory.get(name);
        } else if (videoLegacy.hasOwnProperty(name)) {
            value = preference(videoLegacy[name], fallback);
        } else if ((name === "Hide titles in Home" || name === "Hide titles in Grid View") &&
                   api.memory.has("Always show titles")) {
            var oldTitles = preference("Always show titles", "");
            if (oldTitles === "Yes" || oldTitles === "No") value = oldTitles === "Yes" ? "No" : "Yes";
        } else if (name === "Game details view" &&
                   (api.memory.has("Full details view") || api.memory.has("Game Logo"))) {
            var full = preference("Full details view", "No");
            var logo = preference("Game Logo", "Show");
            if (full === "Yes") value = "Details";
            else if (full === "No" && ["Show", "Text only", "Hide"].indexOf(logo) >= 0)
                value = logo === "Text only" ? "Game Title" : logo === "Hide" ? "Hide" : "Game Logo";
        } else if (name === "Game details background" &&
                   (api.memory.has("Full details view") || api.memory.has("Video preview") ||
                    api.memory.has("Game Background"))) {
            var oldFull = preference("Full details view", "No");
            var oldVideo = preference("Video preview", "Yes");
            if (oldFull === "No" && oldVideo === "Yes") value = "Video";
            else if (oldFull === "Yes" || (oldFull === "No" && oldVideo === "No"))
                value = preference("Game Background", fallback);
        }

        if (fallback === "Yes" || fallback === "No")
            return value === "Yes" || value === "No" ? value : fallback;
        if (/^Collection [1-5]$/.test(name))
            return ["Recently Played", "Most Played", "Recommended", "Top by Publisher", "Top by Genre", "Favorites"].indexOf(value) >= 0 ? value : fallback;
        if (/^Collection [1-5] - Thumbnail$/.test(name) || name === "Grid Thumbnail")
            return ["Wide", "Tall", "Square", "Box Art"].indexOf(value) >= 0 ? value : fallback;
        if (name === "Wide - Ratio" || name === "Tall - Ratio") {
            var ratio = typeof value === "number" || (typeof value === "string" && value.trim() !== "") ? Number(value) : NaN;
            if (!isFinite(ratio) || ratio < 0.01 || ratio > 0.99 ||
                    Math.abs(ratio * 100 - Math.round(ratio * 100)) > 0.00001) return fallback;
            // Il selettore Tall usa storicamente "0.7", quello Wide "0.70".
            return name === "Tall - Ratio" && ratio === 0.7 ? "0.7" : ratio.toFixed(2);
        }
        var allowed = {
            "Settings layout": ["Sidebar", "Tabs"],
            "Game View": ["Grid", "List", "Wheel"],
            "Number of columns": ["3", "4", "5", "6", "7", "8"],
            "Game details background": ["Screenshot", "Fanart", "Video", "None"],
            "Game details view": ["Details", "Game Logo", "Game Title", "Hide"],
            "List density": ["Compact", "Normal", "Large"],
            "List title alignment": ["Left", "Center", "Right"],
            "List width": ["20%", "30%", "40%", "50%", "Full"],
            "List game view": ["Details", "Game Logo", "Game Title", "Hide"],
            "List background": ["Screenshot", "Fanart", "None"],
            "Wheel position": ["Left", "Right"],
            "Wheel size": ["Small", "Medium", "Large"],
            "Wheel background": ["Screenshot", "Fanart", "None"],
            "Wheel highlight type": ["Oval glow", "Logo glow"],
            "On game select": ["Show details", "Launch game"],
            "Home on game select": ["Show details", "Launch game"],
            "Help buttons style": ["Gamepad", "Arcade"]
        };
        // Il numero globale è ormai solo un fallback per le collection.
        if (name === "Number of games showcased") {
            var oldCount = Number(value);
            return isFinite(oldCount) && oldCount >= 1 ? String(Math.min(50, Math.round(oldCount))) : fallback;
        }
        if (name === "Number of columns" && typeof value === "number") value = String(value);
        return allowed.hasOwnProperty(name) && allowed[name].indexOf(value) >= 0 ? value : fallback;
    }

    function readSettings() {
        return {
            PlatformView:                    beta13Preference("Game View"),
            GridThumbnail:                   beta13Preference("Grid Thumbnail"),
            GridColumns:                     beta13Preference("Number of columns"),
            GameBackground:                  beta13Preference("Game details background"),
            GameDetailsView:                 beta13Preference("Game details view"),
            ListDensity:                     beta13Preference("List density"),
            ListTitleAlignment:              beta13Preference("List title alignment"),
            ListWidth:                       beta13Preference("List width"),
            ListGameView:                    beta13Preference("List game view"),
            ListBackground:                  beta13Preference("List background"),
            ListShowScanlines:               beta13Preference("List show scanlines"),
            WheelPosition:                   beta13Preference("Wheel position"),
            WheelSize:                       beta13Preference("Wheel size"),
            WheelBackground:                 beta13Preference("Wheel background"),
            WheelHighlightType:              beta13Preference("Wheel highlight type"),
            WheelShowScanlines:              beta13Preference("Wheel show scanlines"),
            WheelShowMedia:                  beta13Preference("Wheel show media"),
            WheelVideoPreviewAudio:          beta13Preference("Wheel video preview audio"),
            WheelShowDescription:            beta13Preference("Wheel show description"),
            GridGameAction:                  beta13Preference("On game select"),
            HomeGameAction:                  beta13Preference("Home on game select"),
            ListShowMedia:                   beta13Preference("List show media"),
            DetailsShowMedia:                beta13Preference("Game details show media"),
            ShowRelatedGames:                beta13Preference("Show related games"),
            HomeAllowThumbVideo:             beta13Preference("Home allow video thumbnails"),
            HomeThumbVideoAudio:             beta13Preference("Home play video thumbnail audio"),
            HomeHideLogo:                    beta13Preference("Home hide logo on video"),
            GridAllowThumbVideo:             beta13Preference("Grid allow video thumbnails"),
            GridThumbVideoAudio:             beta13Preference("Grid play video thumbnail audio"),
            GridHideLogo:                    beta13Preference("Grid hide logo on video"),
            HideButtonHelp:                  beta13Preference("Hide button help"),
            EnableMouse:                     beta13Preference("Enable mouse"),
            MousePointer:                    beta13Preference("Mouse pointer"),
            HelpButtonsStyle:                beta13Preference("Help buttons style"),
            SettingsLayout:                  beta13Preference("Settings layout"),
            ThemeColor:                      beta13Preference("Theme color"),
            HideHomeTitles:                  beta13Preference("Hide titles in Home"),
            HideGridTitles:                  beta13Preference("Hide titles in Grid View"),
            AnimateHighlight:                beta13Preference("Animate highlight"),
            ShowLaunchLoading:               beta13Preference("Show launch loading"),
            AllowVideoPreviewAudio:          beta13Preference("Video preview audio"),
            ShowScanlines:                   beta13Preference("Show scanlines"),
            ShowcaseCollection1:             beta13Preference("Collection 1"),
            ShowcaseCollection1_Enabled:     beta13Preference("Collection 1 - Enabled"),
            ShowcaseCollection1_Count:       beta13Preference("Collection 1 - Count"),
            ShowcaseCollection1_Thumbnail:   beta13Preference("Collection 1 - Thumbnail"),
            ShowcaseCollection2:             beta13Preference("Collection 2"),
            ShowcaseCollection2_Enabled:     beta13Preference("Collection 2 - Enabled"),
            ShowcaseCollection2_Count:       beta13Preference("Collection 2 - Count"),
            ShowcaseCollection2_Thumbnail:   beta13Preference("Collection 2 - Thumbnail"),
            ShowcaseCollection3:             beta13Preference("Collection 3"),
            ShowcaseCollection3_Enabled:     beta13Preference("Collection 3 - Enabled"),
            ShowcaseCollection3_Count:       beta13Preference("Collection 3 - Count"),
            ShowcaseCollection3_Thumbnail:   beta13Preference("Collection 3 - Thumbnail"),
            ShowcaseCollection4:             beta13Preference("Collection 4"),
            ShowcaseCollection4_Enabled:     beta13Preference("Collection 4 - Enabled"),
            ShowcaseCollection4_Count:       beta13Preference("Collection 4 - Count"),
            ShowcaseCollection4_Thumbnail:   beta13Preference("Collection 4 - Thumbnail"),
            ShowcaseCollection5:             beta13Preference("Collection 5"),
            ShowcaseCollection5_Enabled:     beta13Preference("Collection 5 - Enabled"),
            ShowcaseCollection5_Count:       beta13Preference("Collection 5 - Count"),
            ShowcaseCollection5_Thumbnail:   beta13Preference("Collection 5 - Thumbnail"),
            WideRatio:                       beta13Preference("Wide - Ratio"),
            TallRatio:                       beta13Preference("Tall - Ratio")
        };
    }

    // Diagnostica facoltativa, attiva subito dopo la modifica nel menu.
    property bool debugEnabled: beta13Preference("Debug mode") === "Yes"

    function debugLog(message) {
        if (debugEnabled) console.warn("[bartopOS] " + message);
    }

    onStateChanged: debugLog("state=" + state)

    // Collezioni
    property int currentCollectionIndex: 0
    property int currentGameIndex: 0
    property var currentCollection: currentCollectionIndex >= 0 && currentCollectionIndex < api.collections.count ? api.collections.get(currentCollectionIndex) : null
    property var currentGame

    // Indici salvati per la navigazione
    property int storedHomePrimaryIndex: 0
    property int storedHomeSecondaryIndex: 0
    property int storedCollectionIndex: 0
    property int storedCollectionGameIndex: 0
    property bool restoreGridSelection: false
    property bool restoreHomeSelection: false
    property string restoreGameIdentity: ""
    property string restoreFallbackIdentity: ""
    // Il gioco aperto può appartenere a un'altra piattaforma, senza
    // alterare il contesto della griglia da cui siamo partiti.
    property string gameOriginIdentity: ""
    readonly property int displayedCollectionIndex: state === "gameviewscreen" ?
        Utils.collectionIndexForGame(currentGame, api.collections, currentCollectionIndex) : currentCollectionIndex
    property var homeSession: null
    readonly property var homeSessionIndices: homeSession && api.allGames.count ?
        Utils.homeSampleIndices(api.allGames, homeSession.recommended, homeSession.hints) : ({})

    // Le liste sorgente sono condivise, ma ogni slot espone solo il proprio limite.
    readonly property int homeMaxCount: Math.max(Number(settings.ShowcaseCollection1_Count), Number(settings.ShowcaseCollection2_Count), Number(settings.ShowcaseCollection3_Count), Number(settings.ShowcaseCollection4_Count), Number(settings.ShowcaseCollection5_Count))

    readonly property int homeRecommendedCount: Math.max(1,
        settings.ShowcaseCollection1 === "Recommended" ? Number(settings.ShowcaseCollection1_Count) : 0,
        settings.ShowcaseCollection2 === "Recommended" ? Number(settings.ShowcaseCollection2_Count) : 0,
        settings.ShowcaseCollection3 === "Recommended" ? Number(settings.ShowcaseCollection3_Count) : 0,
        settings.ShowcaseCollection4 === "Recommended" ? Number(settings.ShowcaseCollection4_Count) : 0,
        settings.ShowcaseCollection5 === "Recommended" ? Number(settings.ShowcaseCollection5_Count) : 0)

    // Mantiene le scelte casuali per la sessione, anche ricreando Home.
    function ensureHomeSession() {
        var limit = homeRecommendedCount;
        if (!homeSession || homeSession.limit !== limit)
            homeSession = Utils.createHomeSession(api.allGames, limit, homeSession, Math.random);
    }
    onSettingsChanged: {
        if (settings.EnableMouse !== "Yes" && pointerIdle) { endPointerDrag(); hidePointer(0); }
        if (homeSession) Qt.callLater(ensureHomeSession);
    }

    // Azzera l’indice salvato al cambio di collezione
    onCurrentCollectionIndexChanged: {
        storedCollectionGameIndex = 0;
        currentGameIndex = 0;
        if (mainContent && mainContent.item && collectionScreen && mainContent.status === Loader.Ready)
            Qt.callLater(resetActiveCollection);
    }

    function resetActiveCollection() {
        if (collectionScreen && mainContent.item && mainContent.item.resetCollection)
            mainContent.item.resetCollection();
    }

    // Opzioni di filtraggio
    property bool showFavs: false
    property var sortByFilter: ["title", "genre", "publisher", "rating"]
    property int sortByIndex: 0
    property var orderBy: Qt.AscendingOrder
    property bool steam: !!currentCollection && currentCollection.name === "Steam"
    // Verifica tutte le collezioni, non soltanto la prima.
    function steamExists() {
        for (var i = 0; i < api.collections.count; i++) {
            if (api.collections.get(i).name === "Steam") return true;
        }
        return false;
    }

    // Funzioni per filtri e ordinamento
    function toggleFavs() {
        showFavs = !showFavs;
    }

    function cycleSort() {
        if (sortByIndex < sortByFilter.length - 1)
            sortByIndex++;
        else
            sortByIndex = 0;
    }

    function toggleOrderBy() {
        if (orderBy === Qt.AscendingOrder)
            orderBy = Qt.DescendingOrder;
        else
            orderBy = Qt.AscendingOrder;
    }

    // La schermata corrente rimane invariata per il salvataggio in api.memory.
    property bool launchActive: false
    property bool launchDispatched: false
    property var launchTarget: null

    function launchGame(game) {
        var target = game || currentGame;
        if (!target || launchActive || directLaunchGuard.running) return;

        endPointerDrag();
        // La dissolvenza del cursore non modifica il timing dell'emulatore.
        hidePointer(settings.ShowLaunchLoading === "Yes" ? 300 : 0);
        if (settings.ShowLaunchLoading !== "Yes") {
            // Evita due invocazioni ravvicinate da tastiera o gamepad.
            directLaunchGuard.restart();
            try {
                debugLog("launch " + target.title);
                saveCurrentState(target);
                target.launch();
            } catch (error) {
                debugLog("launch error " + error);
                clearSavedLaunchState();
            }
            return;
        }

        launchTarget = target;
        launchDispatched = false;
        launchActive = true;
        launchOverlay.forceActiveFocus();
        // Il componente invia il gioco soltanto a dissolvenza completata.
    }

    function dispatchLaunch() {
        if (!launchActive || launchDispatched || !launchTarget) return;
        launchDispatched = true;
        try {
            debugLog("launch " + launchTarget.title);
            saveCurrentState(launchTarget);
            launchRecovery.restart();
            launchTarget.launch();
        } catch (error) {
            debugLog("launch error " + error);
            clearSavedLaunchState();
            dismissLoading();
        }
    }

    // Non tenta di chiudere MAME: ripristina soltanto il tema se ancora visibile.
    function dismissLoading() {
        launchRecovery.stop();
        launchActive = false;
        launchDispatched = false;
        launchTarget = null;
        focusMainContent();
    }

    function clearSavedLaunchState() {
        var keys = ["savedState", "savedGame", "savedCollection", "lastState", "lastGameIndices",
                    "storedHomePrimaryIndex", "storedHomeSecondaryIndex", "storedCollectionIndex",
                    "storedCollectionGameIndex", "savedShowFavs", "savedSortByIndex", "savedGameIdentity", "savedCollectionName",
                    "savedLastGameIdentities", "savedGameOriginIdentity", "savedHomeSession", "To Game"];
        keys.forEach(function(key) { api.memory.unset(key); });
    }

    Timer {
        id: directLaunchGuard
        interval: 800
        repeat: false
    }

    Timer {
        id: launchRecovery
        interval: 20000
        repeat: false
        // Pegasus ricarica il tema al rientro. Se l'avvio fallisce oppure viene
        // annullato nel selettore file, evita di lasciare l'overlay bloccato.
        onTriggered: if (launchActive && Qt.application.state === Qt.ApplicationActive) dismissLoading()
    }

    // Salva lo stato prima di avviare un gioco
    function saveCurrentState(game) {
        api.memory.set('savedState', root.state);
        api.memory.set('lastState', JSON.stringify(lastState));
        var all = api.allGames.toVarArray();
        api.memory.set('storedHomePrimaryIndex', storedHomePrimaryIndex);
        api.memory.set('storedHomeSecondaryIndex', storedHomeSecondaryIndex);
        api.memory.set('storedCollectionIndex', currentCollectionIndex);
        api.memory.set('storedCollectionGameIndex', storedCollectionGameIndex);
        api.memory.set('savedShowFavs', showFavs ? 'Yes' : 'No');
        api.memory.set('savedSortByIndex', sortByIndex);

        const savedGameIndex = all.indexOf(game);
        api.memory.set('savedGame', savedGameIndex);
        api.memory.set('savedGameIdentity', Utils.gameIdentity(game));
        api.memory.set('savedCollectionName', currentCollection ? currentCollection.name : "");
        api.memory.set('savedGameOriginIdentity', gameOriginIdentity);
        if (homeSession) api.memory.set('savedHomeSession', JSON.stringify(homeSession));
        debugLog("save game=" + game.title + " allIndex=" + savedGameIndex +
            " gridIndex=" + storedCollectionGameIndex);

        api.memory.set('To Game', 'True');
    }

    // Caricamento dello stato al ritorno dal gioco
    property bool fromGame: api.memory.has('To Game');
    // Ripristina la navigazione validando i dati, anche dopo cambi di libreria.
    function returnedFromGame() {
        try {
            var history = JSON.parse(api.memory.get("lastState") || "[]");
            var validStates = ["showcasescreen", "softwaregridscreen", "softwarescreen", "softwarewheelscreen",
                               "gameviewscreen", "settingsscreen"];
            lastState = Array.isArray(history) ? history.filter(function(value) {
                return validStates.indexOf(value) >= 0;
            }) : [];
            // Le vecchie catene di suggerimenti non devono sopravvivere.
            if (api.memory.get("savedState") === "gameviewscreen")
                lastState = lastState.filter(function(value) { return value !== "gameviewscreen"; });
            gameOriginIdentity = String(api.memory.get("savedGameOriginIdentity") || "");
            var savedCollection = api.memory.has("storedCollectionIndex") ?
                        api.memory.get("storedCollectionIndex") : api.memory.get("savedCollection");
            var collectionIndex = Math.max(0, Math.min(Number(savedCollection) || 0, api.collections.count - 1));
            var collectionName = api.memory.get("savedCollectionName");
            if (collectionName) {
                for (var c = 0; c < api.collections.count; c++) {
                    if (api.collections.get(c).name === collectionName) {
                        collectionIndex = c;
                        break;
                    }
                }
            }
            currentCollectionIndex = collectionIndex;
            storedHomePrimaryIndex = Math.max(0, Number(api.memory.get("storedHomePrimaryIndex")) || 0);
            storedHomeSecondaryIndex = Math.max(0, Number(api.memory.get("storedHomeSecondaryIndex")) || 0);
            storedCollectionGameIndex = Math.max(0, Number(api.memory.get("storedCollectionGameIndex")) || 0);
            var index = Number(api.memory.get("savedGame"));
            restoreGameIdentity = String(api.memory.get("savedGameIdentity") || "");
            restoreFallbackIdentity = "";
            if (restoreGameIdentity)
                index = Utils.findGameIndex(api.allGames.count, function(i) {
                    return api.allGames.get(i);
                }, restoreGameIdentity, index);
            currentGame = index >= 0 && index < api.allGames.count ? api.allGames.get(index) : null;
            debugLog("restore game=" + (currentGame ? currentGame.title : "not found") +
                " allIndex=" + index + " savedGridIndex=" + storedCollectionGameIndex);
            // Il campione resta valido se l'ordine generale cambia.
            var session = JSON.parse(api.memory.get("savedHomeSession") || "null");
            if (session && Array.isArray(session.recommended) &&
                typeof session.publisher === "string" && typeof session.genre === "string")
                homeSession = session;
            // Il medesimo indice deve riferirsi allo stesso modello filtrato e ordinato.
            showFavs = api.memory.get("savedShowFavs") === "Yes";
            sortByIndex = Math.max(0, Math.min(Number(api.memory.get("savedSortByIndex")) || 0,
                sortByFilter.length - 1));
            orderBy = sortByIndex === 3 ? Qt.DescendingOrder : Qt.AscendingOrder;
            var saved = api.memory.get("savedState");
            restoreGridSelection = saved === "softwaregridscreen" || saved === "softwarescreen" || saved === "softwarewheelscreen";
            restoreHomeSelection = saved === "showcasescreen";
            root.state = validStates.indexOf(saved) >= 0 && (saved !== "gameviewscreen" || currentGame) ? saved : "showcasescreen";
        } catch (error) {
            debugLog("restore error " + error);
            lastState = [];
            root.state = "showcasescreen";
        } finally {
            var keys = ["savedState", "savedGame", "savedCollection", "lastState", "lastGame", "lastGameIndices",
                        "storedHomePrimaryIndex", "storedHomeSecondaryIndex", "storedCollectionIndex",
                        "storedCollectionGameIndex", "savedShowFavs", "savedSortByIndex", "savedGameIdentity", "savedCollectionName",
                        "savedLastGameIdentities", "savedGameOriginIdentity", "savedHomeSession", "To Game"];
            keys.forEach(function(key) { api.memory.unset(key); });
        }
    }

    // Palette coordinate: Blue conserva esattamente i colori originali.
    property var theme: {
        var palettes = {
            Blue:     ["#1d253d", "#181f33", "#000000", "#e58200", "#ececec"],
            Porcelain: ["#FFFFFF", "#F5F5F6", "#E9EAEC", "#30343A", "#454950"],
            Amber:    ["#382F21", "#4B3D29", "#151009", "#F3BD50", "#FFF5DE"],
            Outrun:   ["#54244B", "#793052", "#140B2B", "#FF8533", "#FFF2ED"],
            Miami:    ["#07505D", "#116A76", "#08202E", "#FF647D", "#E8FFFF"],
            Inferno:  ["#511E19", "#79342A", "#200909", "#FFB629", "#FFF1E4"],
            Electric: ["#25205F", "#3D3695", "#0D0929", "#D4FF28", "#F1F0FF"]
        };
        var colors = palettes[settings.ThemeColor] || palettes.Blue;
        var light = settings.ThemeColor === "Porcelain";
        // Il focus ha una palette propria, indipendente dall'Accent.
        var focusColors = {Blue: "#FFFFFF", Porcelain: "#E64545",
            Amber: "#FFFFFF", Outrun: "#FFFFFF", Miami: "#FFFFFF",
            Inferno: "#FFFFFF", Electric: "#FFFFFF"};
        var focusColor = focusColors[settings.ThemeColor] || focusColors.Blue;
        return {
            main: colors[0],
            secondary: colors[1],
            bottom: colors[2],
            accent: colors[3],
            highlight: colors[3],
            button: colors[3],
            text: colors[4],
            accentText: light ? "#FFFFFF" : settings.ThemeColor === "Blue" ? colors[4] : "#151515",
            light: light,
            focusBorder: focusColor,
            titleBackground: focusColor,
            titleText: light ? "#FFFFFF" : "#000000",
            mediaBorder: focusColor,
            footer: light ? colors[2] : "#000000",
            toggleOff: light ? "#B7BBC0" : "#666b76",
            toggleOffText: light ? "#30343A" : "#FFFFFF",
            gradientstart: "#00" + colors[0].substring(1),
            gradientend: "#fa" + colors[0].substring(1)
        };
    }

    property real globalMargin: vpx(30)
    property real helpMargin: settings.HideButtonHelp === "No" ? buttonbar.height : 0
    // Altezza immutabile rispetto al focus; le viste tengono libera questa zona.
    readonly property real helpFadeHeight: Math.min(height, vpx(260))
    property int transitionTime: 100

    // Stati delle schermate
    states: [
        State {
            name: "softwarescreen";
        },
        State {
            name: "softwaregridscreen";
        },
        State {
            name: "softwarewheelscreen";
        },
        State {
            name: "showcasescreen";
        },
        State {
            name: "gameviewscreen";
        },
        State {
            name: "settingsscreen";
        }
    ]

    property var lastState: []

    readonly property real inactiveArtworkScale: 0.95
    readonly property bool collectionScreen: state === "softwaregridscreen" || state === "softwarescreen" || state === "softwarewheelscreen"
    readonly property bool mainScreen: state === "showcasescreen" || collectionScreen ||
                                       state === "gameviewscreen" || state === "settingsscreen"
    readonly property bool platformVisible: mainScreen && !launchActive

    // La barra rimane viva tra Home e piattaforme; solo il contenuto viene ricreato.
    property bool focusBarOnLoad: true

    function focusPlatformBar() {
        if (!platformVisible) return;
        focusBarOnLoad = true;
        platformBar.focusCurrent();
    }

    // Indietro dai contenuti non cambia pagina né collezione.
    // Le impostazioni salvate vengono applicate prima di restituire il focus.
    function backToPlatformBar() {
        if (!platformVisible) return;
        sfxBack.play();
        if (state === "settingsscreen") settings = readSettings();
        focusPlatformBar();
    }

    function focusMainContent() {
        if (!mainScreen || launchActive) return;
        focusBarOnLoad = false;
        if (mainContent.status === Loader.Ready && mainContent.item) {
            mainContent.forceActiveFocus();
            if (mainContent.item.activateContent) mainContent.item.activateContent();
        }
    }

    function openPlatform(index) {
        if (launchActive || index < 0 || index >= api.collections.count) return;
        sfxAccept.play();
        if (state === "settingsscreen") settings = readSettings();
        // La conferma cambia il modello, non la zona di navigazione.
        var fromDetails = state === "gameviewscreen" && index === displayedCollectionIndex;
        var selectedIdentity = fromDetails ? Utils.gameIdentity(currentGame) : "";
        focusBarOnLoad = true;
        if (!collectionScreen) {
            lastState = ["showcasescreen"];
        }
        currentCollectionIndex = index;
        var target = settings.PlatformView === "Wheel" ? "softwarewheelscreen" : settings.PlatformView === "Grid" ? "softwaregridscreen" : "softwarescreen";
        restoreGridSelection = fromDetails;
        restoreGameIdentity = selectedIdentity;
        restoreFallbackIdentity = "";
        gameOriginIdentity = "";
        if (state !== target) root.state = target;
        focusPlatformBar();
    }

    function showcaseScreen() {
        if (launchActive) return;
        if (state === "settingsscreen") settings = readSettings();
        sfxAccept.play();
        lastState = [];
        focusBarOnLoad = true;
        gameOriginIdentity = "";
        root.state = "showcasescreen";
        focusPlatformBar();
    }

    function gameDetails(game) {
        if (!game || launchActive) return;
        focusBarOnLoad = false;
        sfxAccept.play();
        // I suggerimenti sostituiscono la scheda, non aggiungono un livello.
        if (state === "gameviewscreen") {
            if (currentGame === game && mainContent.item && mainContent.item.reset)
                mainContent.item.reset();
            else currentGame = game;
            return;
        }
        gameOriginIdentity = Utils.gameIdentity(game);
        currentGame = game;
        lastState.push(state);
        root.state = "gameviewscreen";
    }

    // SU dal primo gruppo azioni rende effettiva la piattaforma mostrata.
    // La semplice selezione di un suggerimento invece non cambia origine.
    function focusGamePlatformBar() {
        if (state === "gameviewscreen" && displayedCollectionIndex >= 0 &&
                displayedCollectionIndex < api.collections.count) {
            var target = settings.PlatformView === "Wheel" ? "softwarewheelscreen" : settings.PlatformView === "Grid" ? "softwaregridscreen" : "softwarescreen";
            var origin = lastState.length ? lastState[lastState.length - 1] : "";
            if (currentCollectionIndex !== displayedCollectionIndex || origin === "showcasescreen") {
                currentCollectionIndex = displayedCollectionIndex;
                gameOriginIdentity = Utils.gameIdentity(currentGame);
                lastState = ["showcasescreen", target];
            }
        }
        focusPlatformBar();
    }

    function settingsScreen() {
        if (launchActive) return;
        if (state === "settingsscreen") {
            focusMainContent();
            return;
        }
        focusBarOnLoad = false;
        sfxAccept.play();
        lastState.push(state);
        root.state = "settingsscreen";
    }

    function previousScreen() {
        var leaving = state;
        sfxBack.play();
        if (state === "settingsscreen") settings = readSettings();
        var target = lastState.length ? lastState.pop() : "showcasescreen";
        // Anche la scelta Grid/List effettuata nelle impostazioni vale al ritorno.
        if (target === "softwarescreen" || target === "softwaregridscreen" || target === "softwarewheelscreen")
            target = settings.PlatformView === "Wheel" ? "softwarewheelscreen" : settings.PlatformView === "Grid" ? "softwaregridscreen" : "softwarescreen";
        if (leaving === "gameviewscreen") {
            if (target === "softwaregridscreen" || target === "softwarescreen") {
                // Il modello filtrato verifica l'identità, poi l'origine.
                restoreGameIdentity = Utils.gameIdentity(currentGame);
                restoreFallbackIdentity = gameOriginIdentity;
                restoreGridSelection = true;
            } else if (target === "showcasescreen") {
                restoreGameIdentity = gameOriginIdentity;
                restoreHomeSelection = storedHomePrimaryIndex > 0;
            }
            gameOriginIdentity = "";
        }
        focusBarOnLoad = target === "showcasescreen" &&
                         (leaving !== "gameviewscreen" || storedHomePrimaryIndex === 0);
        state = target;
        if (mainScreen && focusBarOnLoad) focusPlatformBar();
    }

    // Imposta la schermata iniziale
    Component.onCompleted: {
        root.state = "showcasescreen";

        if (fromGame) {
            returnedFromGame();
            focusBarOnLoad = state === "showcasescreen" && storedHomePrimaryIndex === 0;
        }
        ensureHomeSession();
        if (mainScreen && focusBarOnLoad) focusPlatformBar();
    }

    // Sfondo
    Rectangle {
        id: background

        anchors.fill: parent
        gradient: Gradient {
                      GradientStop { position: 0.2; color: theme.main }
                      GradientStop { position: 1.0; color: theme.bottom }
                  }
    }

    PlatformBar {
        id: platformBar
        anchors.left: parent.left
        anchors.right: parent.right
        y: root.mainScreen ? 0 : -height
        Behavior on y { NumberAnimation { duration: 220; easing.type: Easing.InOutQuad } }
        visible: root.mainScreen
        enabled: root.platformVisible
        compact: root.state !== "showcasescreen"
        homeActive: root.state === "showcasescreen"
        settingsActive: root.state === "settingsscreen"
        detailsActive: root.state === "gameviewscreen"
        galleryActive: (root.state === "gameviewscreen" || root.state === "softwarescreen") &&
                       !!mainContent.item && !!mainContent.item.galleryOpen
        z: 30

        onPlatformAccepted: openPlatform(index)
        onHomeAccepted: showcaseScreen()
        // Il menu nativo non è esposto dall'API pubblica del tema.
        // Il click Home già attiva riporta il focus all'icona; Back hardware apre il menu.
        onHomePointerAccepted: {
            if (root.state === "showcasescreen") focusPlatformBar();
            else showcaseScreen();
        }
        // Indietro dalla barra richiude la galleria, se aperta.
        onBackRequested: {
            if ((root.state === "gameviewscreen" || root.state === "softwarescreen") &&
                    mainContent.item && mainContent.item.galleryOpen) {
                root.focusBarOnLoad = false;
                mainContent.item.closeMedia();
            } else if (root.state === "gameviewscreen") {
                previousScreen();
            } else if (!platformBar.homeActive || platformBar.cursor !== -1) {
                showcaseScreen();
            }
            // In Home con cursore sull'icona, PlatformBar lascia Back a Pegasus.
        }
        onSettingsAccepted: settingsScreen()
        onContentRequested: focusMainContent()
    }

    Loader {
        id: mainContent
        anchors.top: platformBar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        active: root.mainScreen
        visible: active
        clip: true
        asynchronous: true
        sourceComponent: !root.mainScreen ? null :
                         root.state === "showcasescreen" ? showcaseview :
                         root.state === "softwaregridscreen" ? gridview :
                         root.state === "softwarescreen" ? listview :
                         root.state === "softwarewheelscreen" ? wheelview :
                         root.state === "gameviewscreen" ? gameview : settingsview

        onLoaded: {
            if (!root.mainScreen || root.launchActive) return;
            if (root.focusBarOnLoad) {
                // Il caricamento asincrono non deve azzerare il cursore
                // se nel frattempo l'utente ha continuato a navigare la barra.
                if (!platformBar.activeFocus) root.focusPlatformBar();
            } else root.focusMainContent();
        }
    }

    LaunchGame {
        id: launchOverlay
        anchors.fill: parent
        active: root.launchActive
        z: 40
        onReadyToLaunch: root.dispatchLaunch()

        // Prima del dispatch si può annullare; dopo, attendi il recupero.
        onCancelRequested: {
            if (!root.launchDispatched || !launchRecovery.running) root.dismissLoading();
        }
    }

    Component {
        id: showcaseview

        ShowcaseViewMenu { focus: true }
    }

    Component {
        id: gridview

        GridViewMenu { focus: true }
    }

    Component {
        id: listview

        SoftwareListMenu { focus: true }
    }

    Component {
        id: wheelview

        WheelViewMenu { focus: true }
    }

    Component {
        id: gameview

        GameView {
            focus: true
            game: currentGame
        }
    }

    Component {
        id: settingsview

        SettingsScreen { focus: true }
    }

    // Home e griglia disegnano il gradiente tra i piani dei delegate.
    // Gli elenchi lo mantengono globale; nei dettagli è dietro i media.
    HelpFade {
        id: helpFade
        height: helpFadeHeight
        visible: root.mainScreen && settings.HideButtonHelp === "No" &&
                 root.state !== "gameviewscreen" &&
                 root.state !== "softwaregridscreen" &&
                 root.state !== "softwarescreen" &&
                 root.state !== "softwarewheelscreen" &&
                 root.state !== "showcasescreen"
        z: 10
    }

    // Barra dei comandi
    property var currentHelpbarModel
    ButtonHelpBar {
        id: buttonbar
        z: 11

        height: vpx(50)
        anchors {
            left: parent.left; right: parent.right; rightMargin: globalMargin
            bottom: parent.bottom
        }
        visible: settings.HideButtonHelp === "No"
    }

    // Un solo ingresso per il mouse: non interferisce con i tasti né
    // con la gestione dei video. Le viste mantengono interactive: false.
    property var pointerTargets: []
    property var pointerHoverTarget: null
    property var pointerDragTarget: null
    property bool pointerGestureHandled: false
    property real pointerAlpha: 0
    property real pointerLastX: -1
    property real pointerLastY: -1
    NumberAnimation {
        id: pointerFade
        target: root
        property: "pointerAlpha"
        to: 0
    }

    // Riserva geometrica riusabile per le barre orizzontali.
    readonly property real mouseScrollSpace: settings.EnableMouse === "Yes" ? vpx(18) : 0

    EdgeAutoScroll {
        id: edgeScroller
        coordinateRoot: root
        owner: mainContent.item
        collectionIdentity: currentCollection
        navigationContext: root.state + ":" + sortByIndex + ":" + showFavs
        helpTop: buttonbar.visible ? buttonbar.y : root.height
        permitted: settings.EnableMouse === "Yes" && root.mainScreen && !root.launchActive &&
            !root.pointerDragTarget && !pointerBlocker.pressed &&
            Qt.application.state === Qt.ApplicationActive &&
            (root.state === "showcasescreen" || root.state === "softwaregridscreen" ||
             root.state === "softwarescreen" || root.state === "softwarewheelscreen") &&
            !!owner && !!owner.edgeScrollAllowed
        onEngagedChanged: {
            if (engaged) pointerIdle.stop();
            else if (root.pointerAlpha > 0 && !root.pointerDragTarget && !pointerBlocker.pressed)
                pointerIdle.restart();
        }
    }

    Timer {
        id: pointerIdle
        interval: 5000
        repeat: false
        onTriggered: if (!pointerDragTarget && !edgeScroller.engaged) root.hidePointer(300)
    }

    function showPointer() {
        if (settings.EnableMouse !== "Yes" || launchActive) return;
        pointerFade.stop();
        pointerAlpha = 1;
        if (!pointerDragTarget && !edgeScroller.engaged) pointerIdle.restart();
    }

    function hidePointer(duration) {
        edgeScroller.cancel();
        pointerIdle.stop();
        pointerHoverTarget = null;
        pointerFade.stop();
        if (duration > 0 && pointerAlpha > 0) {
            pointerFade.from = pointerAlpha;
            pointerFade.duration = duration;
            pointerFade.start();
        } else pointerAlpha = 0;
    }

    function endPointerDrag() {
        var target = pointerDragTarget;
        pointerDragTarget = null;
        if (target && pointerTargets.indexOf(target) >= 0) target.dragFinished();
    }

    // Chiamato dagli handler reali di tastiera/gamepad, mai dal click.
    function noteKeyboardInput() {
        edgeScroller.cancel();
        if (launchActive) return;
        if (pointerDragTarget) {
            pointerGestureHandled = true;
            endPointerDrag();
        }
        if (pointerAlpha > 0 && (!pointerFade.running || pointerFade.duration !== 200)) hidePointer(200);
    }

    // La cadenza del gamepad è quella emessa da Pegasus/Qt, non un valore
    // presupposto dal tema. Il mouse usa la stessa cadenza al bordo.
    function noteVerticalNavigation(direction, repeated) {
        noteKeyboardInput();
        edgeScroller.observeNavigationRepeat(direction, repeated, Date.now());
    }

    // Il passaggio fuori dall'applicazione non riattiva il puntatore al rientro.
    Connections {
        target: Qt.application
        onStateChanged: if (Qt.application.state !== Qt.ApplicationActive) {
            root.endPointerDrag();
            root.hidePointer(0);
        }
    }


    property real pointerWheelRemainder: 0

    function registerPointerTarget(target) {
        if (pointerTargets.indexOf(target) < 0) pointerTargets.push(target);
    }

    function unregisterPointerTarget(target) {
        var index = pointerTargets.indexOf(target);
        if (pointerHoverTarget === target) pointerHoverTarget = null;
        if (pointerDragTarget === target) { pointerDragTarget = null; if (pointerAlpha > 0) pointerIdle.restart(); }
        if (index >= 0) pointerTargets.splice(index, 1);
    }

    function pointerHit(x, y, kind) {
        // La guida è sovrapposta ai contenuti: non colpire carte coperte.
        if (buttonbar.visible && y >= buttonbar.y) return null;
        if (mainContent.item && mainContent.item.pointerTransition) return null;
        var best = null;
        var priority = -1;
        var gallery = mainContent.item && mainContent.item.galleryOpen;
        var letterModal = mainContent.item && mainContent.item.letterPickerOpen;
        var homePreviewModal = mainContent.item && mainContent.item.homePreviewOpen;
        for (var i = pointerTargets.length - 1; i >= 0; --i) {
            var target = pointerTargets[i];
            if (!target || target.priority <= priority ||
                    (gallery && (target.priority < 20 || (target.draggable && !target.galleryDragAllowed))) ||
                    ((letterModal || homePreviewModal) && target.priority < 90) ||
                    (kind === "wheel" && !target.wheelable) ||
                    (kind === "hover" && !target.hoverable) ||
                    (kind === "click" && !target.clickable) ||
                    (kind === "drag" && !target.draggable)) continue;
            var point = target.mapFromItem(root, x, y);
            if (point.x < 0 || point.y < 0 || point.x >= target.width || point.y >= target.height) continue;
            // Rispetta tutti i ritagli della viewport, non solo il delegate.
            var ancestor = target;
            var valid = true;
            while (ancestor && ancestor !== root) {
                if (!ancestor.visible || !ancestor.enabled || ancestor.opacity === 0) {
                    valid = false; break;
                }
                if (ancestor.clip) {
                    var p = ancestor.mapFromItem(root, x, y);
                    if (p.x < 0 || p.y < 0 || p.x >= ancestor.width || p.y >= ancestor.height) {
                        valid = false; break;
                    }
                }
                ancestor = ancestor.parent;
            }
            if (valid) { best = target; priority = target.priority; }
        }
        return best;
    }

    MouseArea {
        id: pointerBlocker
        anchors.fill: parent
        z: 10000
        focus: false
        hoverEnabled: true
        cursorShape: Qt.BlankCursor
        acceptedButtons: Qt.AllButtons
        preventStealing: true
        propagateComposedEvents: false
        // Il destro viene consumato senza azione. Le barre catturano solo il sinistro.
        onPressed: {
            edgeScroller.cancel();
            mouse.accepted = true;
            if (mouse.button !== Qt.LeftButton) return;
            root.pointerGestureHandled = false;
            if (settings.EnableMouse !== "Yes" || root.launchActive) return;
            root.showPointer();
            var target = root.pointerHit(mouse.x, mouse.y, "drag");
            // Un pannello modale o un bersaglio sopra la barra ha precedenza.
            var top = root.pointerHit(mouse.x, mouse.y, "click");
            if (!target || (top && top.priority > target.priority)) return;
            root.pointerDragTarget = target;
            root.pointerGestureHandled = true;
            pointerIdle.stop();
            var pt = target.mapFromItem(root, mouse.x, mouse.y);
            target.dragStarted(pt.x, pt.y);
        }
        onReleased: {
            mouse.accepted = true;
            if (mouse.button === Qt.LeftButton && root.pointerDragTarget) {
                root.endPointerDrag();
                if (pointerBlocker.containsMouse) root.showPointer();
                else root.hidePointer(0);
            }
        }
        onCanceled: {
            root.endPointerDrag();
            root.hidePointer(0);
        }
        onExited: {
            root.pointerLastX = -1;
            root.pointerLastY = -1;
            if (!root.pointerDragTarget) root.hidePointer(0);
        }
        onPositionChanged: {
            // Una variazione di layout non deve riattivare il cursore fermo.
            if (mouse.x === root.pointerLastX && mouse.y === root.pointerLastY && !root.pointerDragTarget) return;
            root.pointerLastX = mouse.x;
            root.pointerLastY = mouse.y;
            if (settings.EnableMouse !== "Yes" || root.launchActive) return;
            root.showPointer();
            if (root.pointerDragTarget) {
                var pt = root.pointerDragTarget.mapFromItem(root, mouse.x, mouse.y);
                root.pointerDragTarget.dragMoved(pt.x, pt.y);
                return;
            }
            // Il bordo ha precedenza sul puntamento delle carte che scorrono.
            // Non lasciare che i delegate riciclati cambino di nuovo l'indice.
            if (!pressed && edgeScroller.updatePosition(mouse.x, mouse.y)) {
                root.pointerHoverTarget = null;
                return;
            }
            var target = root.pointerHit(mouse.x, mouse.y, "hover");
            if (root.pointerHoverTarget !== target) {
                root.pointerHoverTarget = target;
                if (target) target.pointed();
            }
        }
        onClicked: {
            mouse.accepted = true;
            if (settings.EnableMouse !== "Yes" || root.launchActive ||
                    mouse.button !== Qt.LeftButton || root.pointerGestureHandled) return;
            root.showPointer();
            var target = root.pointerHit(mouse.x, mouse.y, "click");
            if (target) target.clicked();
        }
        onDoubleClicked: mouse.accepted = true
        onPressAndHold: mouse.accepted = true
        onWheel: {
            edgeScroller.cancel();
            wheel.accepted = true;
            if (settings.EnableMouse !== "Yes" || root.launchActive) return;
            root.showPointer();
            if (root.pointerDragTarget) return;
            var target = root.pointerHit(wheel.x, wheel.y, "wheel");
            if (!target) return;
            var delta = wheel.angleDelta.y || wheel.angleDelta.x;
            if (!delta) return;
            if (root.pointerWheelRemainder * delta < 0) root.pointerWheelRemainder = 0;
            root.pointerWheelRemainder += delta;
            var steps = Math.min(5, Math.floor(Math.abs(root.pointerWheelRemainder) / 120));
            if (!steps) return;
            var direction = root.pointerWheelRemainder > 0 ? -1 : 1;
            root.pointerWheelRemainder %= 120;
            for (var step = 0; step < steps; step++) {
                if (root.pointerTargets.indexOf(target) < 0) break;
                target.scrolled(direction);
            }
        }
    }

    PointerCursor {
        z: 10001
        visible: settings.EnableMouse === "Yes" && opacity > 0
        opacity: root.pointerAlpha

        pointerStyle: settings.MousePointer
        x: pointerBlocker.mouseX - hotspotX
        y: pointerBlocker.mouseY - hotspotY
    }

    ///////////////////
    // EFFETTI SONORI //
    ///////////////////
    SoundEffect {
        id: sfxNav
        source: "assets/sfx/navigation.wav"
        volume: 1.0
    }

    SoundEffect {
        id: sfxBack
        source: "assets/sfx/back.wav"
        volume: 1.0
    }

    SoundEffect {
        id: sfxAccept
        source: "assets/sfx/accept.wav"
    }

    SoundEffect {
        id: sfxToggle
        source: "assets/sfx/toggle.wav"
    }

}
