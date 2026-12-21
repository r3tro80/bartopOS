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

FocusScope {
    id: root

    readonly property bool tabsLayout: settings.SettingsLayout === "Tabs"

    // Riparte dalla prima opzione della categoria senza spostare il focus.
    // forceLayout applica anche le righe aggiunte dinamicamente prima del reset.
    property bool optionsInitialized: false

    function resetOptionsPosition() {
        settingsList.cancelFlick();
        settingsList.forceLayout();
        if (settingsList.count > 0) settingsList.currentIndex = 0;
        settingsList.forceLayout();
        settingsList.positionViewAtBeginning();
    }

    function activateContent() {
        pagelist.forceActiveFocus();
        resetOptionsPosition();
    }

    // Il tasto Indietro nell'intestazione è navigabile da entrambe le colonne.
    property bool backFromOptions: false

    function focusBackButton(fromOptions) {
        backFromOptions = fromOptions;
        backButton.forceActiveFocus();
    }

    function returnFromBackButton() {
        if (backFromOptions && settingsList.count > 0) settingsList.forceActiveFocus();
        else pagelist.forceActiveFocus();
    }

    ListModel {
        id: settingsModel

        ListElement {
            settingName: "Allow video thumbnails"
            setting: "Yes,No"
        }
        ListElement {
            settingName: "Animate highlight"
            setting: "No,Yes"
        }
        ListElement {
            settingName: "Show loading screen"
            setting: "No,Yes"
        }

        ListElement {
            settingName: "Hide titles in Home"
            setting: "Yes,No"
        }
        ListElement {
            settingName: "Hide help buttons"
            setting: "No,Yes"
        }
        ListElement {
            settingName: "Enable mouse"
            setting: "No,Yes"
        }
        ListElement {
            settingName: "Theme color"
            setting: "Blue,Porcelain,Amber,Outrun,Miami,Inferno,Electric"
        }
        ListElement {
            settingName: "Settings layout"
            setting: "Sidebar,Tabs"
        }
    }

    property var generalPage: {
        return {
            pageName: "General",
            listmodel: settingsModel
        }
    }

    ListModel {
        id: advancedSettingsModel
        ListElement {
            settingName: "Debug mode"
            setting: "No,Yes"
        }
        ListElement {
            settingName: "Wide - Ratio"
            setting: "0.64,0.65,0.66,0.67,0.68,0.69,0.70,0.71,0.72,0.73,0.74,0.75,0.76,0.77,0.78,0.79,0.80,0.81,0.82,0.83,0.84,0.85,0.86,0.87,0.88,0.89,0.90,0.91,0.92,0.93,0.94,0.95,0.96,0.97,0.98,0.99,0.01,0.02,0.03,0.04,0.05,0.06,0.07,0.08,0.09,0.10,0.11,0.12,0.13,0.14,0.15,0.16,0.17,0.18,0.19,0.20,0.21,0.22,0.23,0.24,0.25,0.26,0.27,0.28,0.29,0.30,0.31,0.32,0.33,0.34,0.35,0.36,0.37,0.38,0.39,0.40,0.41,0.42,0.43,0.44,0.45,0.46,0.47,0.48,0.49,0.50,0.51,0.52,0.53,0.54,0.55,0.56,0.57,0.58,0.59,0.60,0.61,0.62,0.63"
        }
        ListElement {
            settingName: "Tall - Ratio"
            setting: "0.66,0.67,0.68,0.69,0.7,0.71,0.72,0.73,0.74,0.75,0.76,0.77,0.78,0.79,0.80,0.81,0.82,0.83,0.84,0.85,0.86,0.87,0.88,0.89,0.90,0.91,0.92,0.93,0.94,0.95,0.96,0.97,0.98,0.99,0.01,0.02,0.03,0.04,0.05,0.06,0.07,0.08,0.09,0.10,0.11,0.12,0.13,0.14,0.15,0.16,0.17,0.18,0.19,0.20,0.21,0.22,0.23,0.24,0.25,0.26,0.27,0.28,0.29,0.30,0.31,0.32,0.33,0.34,0.35,0.36,0.37,0.38,0.39,0.40,0.41,0.42,0.43,0.44,0.45,0.46,0.47,0.48,0.49,0.50,0.51,0.52,0.53,0.54,0.55,0.56,0.57,0.58,0.59,0.60,0.61,0.62,0.63,0.64,0.65"
        }
    }

    property var advancedPage: {
        return {
            pageName: "Advanced",
            listmodel: advancedSettingsModel
        }
    }

    ListModel {
        id: showcaseSettingsModel
        ListElement {
            settingName: "Number of games showcased"
            setting: "15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,1,2,3,4,5,6,7,8,9,10,11,12,13,14"
        }
        ListElement {
            settingName: "Collection 1"
            setting: "Recently Played,Most Played,Recommended,Top by Publisher,Top by Genre,None,Favorites"
        }
        ListElement {
            settingName: "Collection 1 - Thumbnail"
            setting: "Wide,Tall,Square"
        }
        ListElement {
            settingName: "Collection 2"
            setting: "Most Played,Recommended,Top by Publisher,Top by Genre,None,Favorites,Recently Played"
        }
        ListElement {
            settingName: "Collection 2 - Thumbnail"
            setting: "Wide,Tall,Square"
        }
        ListElement {
            settingName: "Collection 3"
            setting: "Top by Publisher,Top by Genre,None,Favorites,Recently Played,Most Played,Recommended"
        }
        ListElement {
            settingName: "Collection 3 - Thumbnail"
            setting: "Wide,Tall,Square"
        }
        ListElement {
            settingName: "Collection 4"
            setting: "Top by Genre,None,Favorites,Recently Played,Most Played,Recommended,Top by Publisher"
        }
        ListElement {
            settingName: "Collection 4 - Thumbnail"
            setting: "Wide,Tall,Square"
        }
        ListElement {
            settingName: "Collection 5"
            setting: "None,Favorites,Recently Played,Most Played,Recommended,Top by Publisher,Top by Genre"
        }
        ListElement {
            settingName: "Collection 5 - Thumbnail"
            setting: "Wide,Tall,Square"
        }
        ListElement {
            settingName: "On game select"
            setting: "Show details,Launch game"
        }

    }

    property var showcasePage: {
        return {
            pageName: "Home page",
            listmodel: showcaseSettingsModel
        }
    }

    ListModel {
        id: gridSettingsModel

        // Seleziona la modalita di visualizzazione dei giochi della piattaforma.
        ListElement {
            settingName: "Game View"
            setting: "Grid,List"
        }

    }

    property var gridPage: {
        return {
            pageName: "Platform page",
            listmodel: gridSettingsModel
        }
    }

    ListModel {
        id: gameSettingsModel

        ListElement {
            settingName: "Game View"
            setting: "Details,Game Logo,Game Title,Hide"
        }
        ListElement {
            settingName: "Background"
            setting: "Screenshot,Fanart,Video,None"
        }
    }

    property var gamePage: {
        return {
            pageName: "Game details",
            listmodel: gameSettingsModel
        }
    }

    // Mostra le opzioni dipendenti da video e guida pulsanti.
    // Mantiene i selettori principali e tutte le preferenze memorizzate.
    function syncGeneralOptions() {
        var expanded = settingsModel.count > 1 &&
            settingsModel.get(1).settingName === "Play audio on video thumbnail";
        if (settings.AllowThumbVideo === "Yes" && !expanded) {
            settingsModel.insert(1, {settingName: "Play audio on video thumbnail", setting: "No,Yes"});
            settingsModel.insert(2, {settingName: "Hide logo when thumbnail video plays", setting: "No,Yes"});
        } else if (settings.AllowThumbVideo !== "Yes" && expanded) {
            settingsModel.remove(1, 2);
        }

        // Cerca la voce principale dopo l'eventuale variazione delle righe video.
        for (var i = 0; i < settingsModel.count; i++) {
            if (settingsModel.get(i).settingName !== "Hide help buttons") continue;
            var hasStyle = i + 1 < settingsModel.count &&
                settingsModel.get(i + 1).settingName === "Help buttons style";
            if (settings.HideButtonHelp === "No" && !hasStyle)
                settingsModel.insert(i + 1, {settingName: "Help buttons style", setting: "Gamepad,Arcade"});
            else if (settings.HideButtonHelp !== "No" && hasStyle)
                settingsModel.remove(i + 1, 1);
            break;
        }

        // Il puntatore compare solo quando il controllo mouse è attivo.
        for (var j = 0; j < settingsModel.count; j++) {
            if (settingsModel.get(j).settingName !== "Enable mouse") continue;
            var hasPointer = j + 1 < settingsModel.count &&
                settingsModel.get(j + 1).settingName === "Mouse pointer";
            if (settings.EnableMouse === "Yes" && !hasPointer)
                settingsModel.insert(j + 1, {settingName: "Mouse pointer", setting: "Arrow,Lightgun,Arcade,Pixel,Cartoon"});
            else if (settings.EnableMouse !== "Yes" && hasPointer)
                settingsModel.remove(j + 1, 1);
            break;
        }
    }

    // Inserisce solo le righe pertinenti, senza azzerare il selettore corrente.
    function syncPlatformOptions() {
        if (gridSettingsModel.count > 1) gridSettingsModel.remove(1, gridSettingsModel.count - 1);
        if (settings.PlatformView === "Grid") {
            gridSettingsModel.append({settingName: "Grid Thumbnail", setting: "Wide,Tall,Square,Box Art"});
            gridSettingsModel.append({settingName: "Number of columns", setting: "3,4,5,6,7,8"});
            gridSettingsModel.append({settingName: "Hide titles in Grid View", setting: "Yes,No"});
            gridSettingsModel.append({settingName: "On game select", setting: "Show details,Launch game"});
        } else {
            gridSettingsModel.append({settingName: "List density", setting: "Compact,Normal,Large"});
            gridSettingsModel.append({settingName: "List width", setting: "20%,30%,40%,50%"});
            gridSettingsModel.append({settingName: "List game view", setting: "Details,Game Logo,Game Title,Hide"});
            gridSettingsModel.append({settingName: "Background", setting: "Screenshot,Fanart,None"});
            syncListBackgroundOptions();
        }
    }

    // Mantiene il delegate Background durante il cambio del valore.
    function syncListBackgroundOptions() {
        if (settings.PlatformView !== "List") return;
        if (gridSettingsModel.count > 5) gridSettingsModel.remove(5, gridSettingsModel.count - 5);
        if (settings.ListBackground !== "None")
            gridSettingsModel.append({settingName: "Show scanlines", setting: "Yes,No"});
        gridSettingsModel.append({settingName: "Show media", setting: "Yes,No"});
    }

    function syncDetailsOptions() {
        if (gameSettingsModel.count > 2) gameSettingsModel.remove(2, gameSettingsModel.count - 2);
        if (settings.GameBackground === "Video")
            gameSettingsModel.append({settingName: "Play audio on video background", setting: "No,Yes"});
        if (settings.GameBackground !== "None")
            gameSettingsModel.append({settingName: "Show scanlines", setting: "Yes,No"});
        gameSettingsModel.append({settingName: "Show media", setting: "Yes,No"});
        gameSettingsModel.append({settingName: "Show related games", setting: "Yes,No"});
    }

    function storageKey(name, model) {
        if (name === "Show loading screen") return "Show launch loading";
        if (name === "Hide help buttons") return "Hide button help";
        if (name === "Play audio on video thumbnail") return "Play video thumbnail audio";
        // Stesso nome visibile, ma preferenze Home e Grid indipendenti.
        if (name === "On game select" && model === showcaseSettingsModel)
            return "Home on game select";
        if (model === gameSettingsModel) {
            if (name === "Game View") return "Game details view";
            if (name === "Background") return "Game details background";
            if (name === "Show media") return "Game details show media";
            if (name === "Play audio on video background") return "Video preview audio";
        }
        if (model === gridSettingsModel) {
            if (name === "Show media") return "List show media";
            if (name === "Background") return "List background";
            if (name === "Show scanlines") return "List show scanlines";
        }
        return name;
    }

    Component.onCompleted: {
        syncGeneralOptions();
        syncPlatformOptions();
        syncDetailsOptions();
        optionsInitialized = true;
        resetOptionsPosition();
    }

    property var settingsArr: [generalPage, showcasePage, gridPage, gamePage, advancedPage]

    property real itemheight: vpx(52)

    Rectangle {
        id: header

        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
        }
        height: vpx(62)
        gradient: Gradient {
                      GradientStop { position: 0.1; color: theme.main }
                      GradientStop { position: 1.0; color: "transparent" }
                  }
        z: 5

        // Titolo della pagina e comando Indietro
        Text {
            id: headertitle

            text: "Settings"

            anchors {
                top: parent.top;
                left: parent.left; leftMargin: globalMargin
                right: backButton.left; rightMargin: vpx(12)
                bottom: parent.bottom
            }

            color: theme.text
            font.family: titleFont.name
            font.pixelSize: vpx(30)
            font.bold: true
            horizontalAlignment: Text.AlignHLeft
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight

        }

        Rectangle {
            id: backButton
            PointerTarget {
                priority: 10
                onPointed: { backButton.forceActiveFocus(); }
                onClicked: { showcaseScreen(); }
            }

            anchors.right: parent.right
            anchors.rightMargin: globalMargin
            anchors.verticalCenter: parent.verticalCenter
            width: vpx(34)
            height: width
            radius: height / 2
            color: "transparent"

            FocusOutline {
                anchors.fill: parent
                focused: backButton.activeFocus
                cornerRadius: parent.radius
            }

            ThemedIcon {
                anchors.centerIn: parent
                width: vpx(19)
                height: width
                iconSource: "../assets/images/icon_back.svg"
                fillMode: Image.PreserveAspectFit
                asynchronous: true
            }

            Keys.onUpPressed: { noteKeyboardInput();
                sfxNav.play();
                focusPlatformBar();
            }
            Keys.onDownPressed: { noteKeyboardInput();
                sfxNav.play();
                root.returnFromBackButton();
            }
            Keys.onLeftPressed: { noteKeyboardInput();
                sfxNav.play();
                pagelist.forceActiveFocus();
            }
            Keys.onRightPressed: { noteKeyboardInput();
                if (settingsList.count > 0) {
                    sfxNav.play();
                    settingsList.forceActiveFocus();
                }
            }
            Keys.onPressed: { noteKeyboardInput();
                if (api.keys.isAccept(event) || api.keys.isCancel(event)) {
                    event.accepted = true;
                    if (!event.isAutoRepeat) backToPlatformBar();
                }
            }
        }
    }

    // Le due disposizioni condividono liste, indici e salvataggio.
    ListView {
        id: pagelist
        interactive: false
        keyNavigationEnabled: true

        PointerTarget {
            parent: pagelist
            priority: 1
            hoverable: false
            clickable: false
            wheelable: true
            onScrolled: { pagelist.forceActiveFocus(); pagelist.currentIndex = Math.max(0, Math.min(pagelist.count - 1, pagelist.currentIndex + direction)); }
        }
        focus: true

        x: globalMargin
        y: header.height + vpx(4)
        width: root.tabsLayout ? Math.max(0, root.width - globalMargin * 2) :
                                Math.min(vpx(300), root.width * 0.26)
        height: root.tabsLayout ? itemheight : Math.max(0, root.height - y)
        orientation: root.tabsLayout ? ListView.Horizontal : ListView.Vertical
        bottomMargin: root.tabsLayout ? 0 : helpMargin + vpx(8)
        preferredHighlightBegin: 0
        preferredHighlightEnd: root.tabsLayout ? width : Math.max(0, height - bottomMargin)
        highlightRangeMode: root.tabsLayout ? ListView.NoHighlightRange : ListView.ApplyRange
        spacing: vpx(6)
        model: settingsArr
        clip: true

        delegate: Item {
            id: pageRow
            PointerTarget {
                priority: 10
                hoverable: false
                onClicked: { pagelist.forceActiveFocus(); pagelist.currentIndex = index; }
            }
            property bool selected: ListView.isCurrentItem
            width: root.tabsLayout ? Math.max(0, (pagelist.width - (pagelist.count - 1) * pagelist.spacing) /
                                              Math.max(1, pagelist.count)) : pagelist.width
            height: itemheight

            // Le categorie sono solo testo, come i loghi della barra sistemi.
            FocusOutline {
                anchors.fill: parent
                anchors.margins: vpx(4)
                focused: pageRow.selected && pagelist.activeFocus
                cornerRadius: vpx(10)
            }
            Text {
                anchors.fill: parent
                anchors.margins: vpx(12)
                text: modelData.pageName
                color: pageRow.selected ? theme.accent : theme.text
                opacity: pageRow.selected ? 1 : 0.65
                font.family: subtitleFont.name
                font.pixelSize: vpx(20)
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: root.tabsLayout ? Text.AlignHCenter : Text.AlignLeft
                elide: Text.ElideRight
            }
        }

        function enterOptions() {
            if (settingsList.count > 0) {
                settingsList.forceActiveFocus();
                root.resetOptionsPosition();
            }
        }

        Keys.onUpPressed: { noteKeyboardInput();
            sfxNav.play();
            if (root.tabsLayout || currentIndex <= 0) root.focusBackButton(false);
            else decrementCurrentIndex();
        }
        Keys.onDownPressed: { noteKeyboardInput();
            sfxNav.play();
            if (root.tabsLayout) enterOptions();
            else incrementCurrentIndex();
        }
        Keys.onLeftPressed: { noteKeyboardInput();
            if (root.tabsLayout) { sfxNav.play(); decrementCurrentIndex(); }
        }
        Keys.onRightPressed: { noteKeyboardInput();
            sfxNav.play();
            if (root.tabsLayout) incrementCurrentIndex();
            else enterOptions();
        }
        Keys.onPressed: { noteKeyboardInput();
            if (api.keys.isAccept(event) && !event.isAutoRepeat) {
                event.accepted = true;
                sfxAccept.play();
                enterOptions();
            }
            if (api.keys.isCancel(event) && !event.isAutoRepeat) {
                event.accepted = true;
                backToPlatformBar();
            }
        }
    }

    ListView {
        id: settingsList
        interactive: false
        keyNavigationEnabled: true

        PointerTarget {
            parent: settingsList
            priority: 1
            hoverable: false
            clickable: false
            wheelable: true
            onScrolled: { settingsList.forceActiveFocus(); settingsList.currentIndex = Math.max(0, Math.min(settingsList.count - 1, settingsList.currentIndex + direction)); }
        }
        x: root.tabsLayout ? globalMargin : pagelist.x + pagelist.width + vpx(16)
        y: root.tabsLayout ? pagelist.y + pagelist.height + vpx(12) : pagelist.y
        width: Math.max(0, root.width - x - globalMargin)
        height: Math.max(0, root.height - y)
        model: pagelist.currentIndex >= 0 && pagelist.currentIndex < settingsArr.length ?
                   settingsArr[pagelist.currentIndex].listmodel : null
        // Cambio categoria: il nuovo modello parte dall'alto anche via mouse.
        onModelChanged: if (root.optionsInitialized) root.resetOptionsPosition()
        spacing: vpx(5)
        orientation: ListView.Vertical
        // Mantiene la riga attiva nella zona leggibile anche a fine elenco.
        readonly property real fadeClearance: Math.min(Math.max(0, helpMargin > 0 ? helpFadeHeight - vpx(8) : 0),
            Math.max(0, height - itemheight))
        bottomMargin: fadeClearance
        preferredHighlightBegin: Math.max(0, Math.min(height / 2 - itemheight, height - fadeClearance - itemheight))
        preferredHighlightEnd: Math.max(0, Math.min(height / 2, height - fadeClearance))
        // Il pannello non deve scorrere per un highlight non attivo.
        highlightRangeMode: activeFocus ? ListView.ApplyRange : ListView.NoHighlightRange
        highlightMoveDuration: 100
        clip: true

        delegate: Item {
            id: settingRow
            PointerTarget {
                priority: 10
                onPointed: { settingRow.pointRow(); }
                onClicked: { settingRow.pointRow(); settingRow.acceptSetting(); }
            }
            property bool selected: ListView.isCurrentItem && settingsList.activeFocus
            property var settingList: setting.split(',')
            property string memoryKey: root.storageKey(settingName, settingsList.model)
            property string value: settingList[savedIndex]
            property bool isToggle: settingList.length === 2 && settingList.indexOf("Yes") >= 0 &&
                                    settingList.indexOf("No") >= 0
            property bool isColor: settingName === "Theme color"
            property bool isController: settingName === "Help buttons style"
            property bool isPointer: settingName === "Mouse pointer"
            property bool isSegment: !isToggle && !isColor && settingList.length <= 6
            property bool editing: false
            property int draftIndex: savedIndex
            onSelectedChanged: if (!selected) editing = false
            onEditingChanged: {
                if (selected) currentHelpbarModel = editing ? editHelpModel : settingsHelpModel;
            }
            property int savedIndex: {
                var existing = settingList.indexOf(beta13Preference(memoryKey));
                if (existing >= 0) return existing;
                var previous = Number(api.memory.get(memoryKey + "Index")) || 0;
                return Math.max(0, Math.min(previous, settingList.length - 1));
            }

            function pointRow() {
                if (!settingsList.activeFocus || settingsList.currentIndex !== index) {
                    settingsList.forceActiveFocus();
                    settingsList.currentIndex = index;
                }
            }

            function chooseValue(valueIndex) {
                pointRow();
                if (savedIndex === valueIndex) return;
                savedIndex = valueIndex;
                saveSetting();
                sfxToggle.play();
            }

            // Un solo percorso salva il valore, aggiorna il tema e mantiene il focus.
            function saveSetting() {
                api.memory.set(memoryKey + "Index", savedIndex);
                api.memory.set(memoryKey, value);
                if (settingName === "Debug mode") debugEnabled = value === "Yes";
                settings = readSettings();
                if (memoryKey === "Allow video thumbnails" || memoryKey === "Hide button help" || memoryKey === "Enable mouse")
                    root.syncGeneralOptions();
                if (memoryKey === "Game View") root.syncPlatformOptions();
                if (memoryKey === "Game details background") root.syncDetailsOptions();
                if (memoryKey === "List background") root.syncListBackgroundOptions();
            }
            // Le liste lunghe hanno una modalità esplicita di modifica.
            function acceptSetting() {
                if (isToggle || isColor || isSegment) {
                    changeSetting(1);
                } else if (editing) {
                    savedIndex = draftIndex;
                    saveSetting();
                    editing = false;
                    sfxToggle.play();
                } else {
                    draftIndex = savedIndex;
                    editing = true;
                    sfxAccept.play();
                }
            }

            function changeDraft(direction) {
                draftIndex = (draftIndex + direction + settingList.length) % settingList.length;
                sfxToggle.play();
            }

            function changeSetting(direction) {
                savedIndex = (savedIndex + direction + settingList.length) % settingList.length;
                saveSetting();
                sfxToggle.play();
                settingsList.positionViewAtIndex(settingsList.currentIndex, ListView.Contain);
            }

            width: settingsList.width
            height: itemheight
            focus: ListView.isCurrentItem

            Rectangle {
                anchors.fill: parent
                anchors.margins: vpx(3)
                radius: vpx(10)
                color: theme.secondary
                opacity: settingRow.selected ? 1 : 0.8
            }

            FocusOutline {
                anchors.fill: parent
                anchors.margins: vpx(3)
                focused: settingRow.selected
                cornerRadius: vpx(10)
            }

            Text {
                anchors.left: parent.left
                anchors.leftMargin: vpx(20)
                anchors.right: valuePanel.left
                anchors.rightMargin: vpx(10)
                anchors.verticalCenter: parent.verticalCenter
                text: settingName
                color: theme.text
                font.family: bodyFont.name
                font.pixelSize: vpx(19)
                elide: Text.ElideRight
            }

            Item {
                id: valuePanel
                // Soltanto la riga dei cursori riserva più spazio alle cinque anteprime.
                width: settingRow.isPointer ? Math.min(parent.width * 0.72, vpx(520)) :
                    Math.min(parent.width * 0.56, vpx(440))
                height: parent.height
                anchors.right: parent.right
                anchors.rightMargin: vpx(16)

                // Interruttore grafico; il bersaglio dell’intera riga gestisce il click.
                Row {
                    visible: settingRow.isToggle
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: vpx(10)
                    Text {
                        text: settingRow.value
                        color: theme.text
                        font.family: subtitleFont.name
                        font.pixelSize: vpx(18)
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Rectangle {
                        width: vpx(48)
                        height: vpx(26)
                        radius: height / 2
                        color: settingRow.value === "Yes" ? theme.accent : theme.toggleOff
                        anchors.verticalCenter: parent.verticalCenter
                        Rectangle {
                            width: vpx(20)
                            height: width
                            radius: width / 2
                            color: settingRow.value === "Yes" ? theme.accentText : theme.toggleOffText
                            y: (parent.height - height) / 2
                            x: settingRow.value === "Yes" ? parent.width - width - vpx(3) : vpx(3)
                        }
                    }
                }

                // Il nome del tema occupa uno spazio stabile prima dei pallini.
                Row {
                    visible: settingRow.isColor
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: vpx(5)
                    Text {
                        width: Math.min(vpx(85), valuePanel.width * 0.35)
                        text: settingRow.value
                        color: theme.text
                        font.family: subtitleFont.name
                        font.pixelSize: vpx(18)
                        elide: Text.ElideRight
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Repeater {
                        model: settingRow.isColor ?
                               ["#1d253d", "#FFFFFF", "#F3BD50", "#793052", "#116A76", "#FF6347", "#D4FF28"] : []
                        Rectangle {
                            width: Math.max(1, Math.min(vpx(21), (valuePanel.width * 0.65 - vpx(35)) / 7))
                            height: width
                            radius: width / 2
                            color: modelData
                            border.color: theme.focusBorder
                            border.width: index === settingRow.savedIndex ? vpx(2) : (modelData === "#FFFFFF" ? vpx(1) : 0)
                            PointerTarget {
                                priority: 15
                                onPointed: { settingRow.pointRow(); }
                                onClicked: { settingRow.chooseValue(index); }
                            }
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }

                // Valori brevi mostrati insieme, con la scelta attuale evidenziata.
                Row {
                    visible: settingRow.isSegment
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: vpx(3)
                    Repeater {
                        model: settingRow.isSegment ? settingRow.settingList : []
                        Rectangle {
                            width: Math.max(1, Math.min(settingRow.settingList.length === 6 ? vpx(44) : vpx(112),
                                (valuePanel.width - (settingRow.settingList.length - 1) * vpx(3)) / settingRow.settingList.length))
                            height: vpx(30)
                            radius: vpx(6)
                            color: index === settingRow.savedIndex ? theme.accent : "transparent"
                            PointerTarget {
                                priority: 15
                                onPointed: { settingRow.pointRow(); }
                                onClicked: { settingRow.chooseValue(index); }
                            }
                            Row {
                                anchors.centerIn: parent
                                spacing: settingRow.isPointer ? vpx(2) : vpx(4)
                                ThemedIcon {
                                    width: visible ? vpx(20) : 0
                                    height: vpx(20)
                                    visible: settingRow.isController && parent.parent.width >= vpx(82)
                                    asynchronous: true
                                    fillMode: Image.PreserveAspectFit
                                    tintColor: index === settingRow.savedIndex ? theme.accentText : theme.text
                                    iconSource: settingRow.isController ? "../assets/images/controller/4-" +
                                        (modelData === "Arcade" ? "arcade" : "gamepad") + ".png" : ""
                                }
                                PointerCursor {
                                    width: visible ? vpx(16) : 0
                                    height: width
                                    visible: settingRow.isPointer
                                    pointerStyle: modelData
                                }
                                Text {
                                    width: Math.max(1, Math.min(implicitWidth, parent.parent.width - vpx(6) -
                                        (settingRow.isController && parent.parent.width >= vpx(82) ? vpx(24) : settingRow.isPointer ? vpx(20) : 0)))
                                    text: modelData
                                    color: index === settingRow.savedIndex ? theme.accentText : theme.text
                                    font.family: subtitleFont.name
                                    font.pixelSize: vpx(15)
                                    elide: Text.ElideRight
                                    horizontalAlignment: Text.AlignHCenter
                                }
                            }
                        }
                    }
                }

                // Le frecce SVG sono le stesse della barra sistemi.
                Row {
                    visible: !settingRow.isToggle && !settingRow.isColor && !settingRow.isSegment
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: vpx(8)
                    ThemedIcon {
                        width: vpx(12); height: width
                        anchors.verticalCenter: parent.verticalCenter
                        iconSource: "../assets/images/icon_scroll_arrow.svg"
                        rotation: 180
                        PointerTarget {
                            priority: 15
                            onPointed: { settingRow.pointRow(); }
                            onClicked: { settingRow.pointRow(); if (settingRow.editing) settingRow.changeDraft(-1); else settingRow.changeSetting(-1); }
                        }
                        opacity: settingRow.editing ? 1 : 0.45
                        asynchronous: true
                    }
                    Text {
                        width: Math.max(1, valuePanel.width - vpx(40))
                        text: settingRow.editing ? settingRow.settingList[settingRow.draftIndex] : settingRow.value
                        color: settingRow.editing ? theme.accent : theme.text
                        font.family: subtitleFont.name
                        font.pixelSize: vpx(18)
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                    }
                    ThemedIcon {
                        width: vpx(12); height: width
                        anchors.verticalCenter: parent.verticalCenter
                        iconSource: "../assets/images/icon_scroll_arrow.svg"
                        opacity: settingRow.editing ? 1 : 0.45
                        PointerTarget {
                            priority: 15
                            onPointed: { settingRow.pointRow(); }
                            onClicked: { settingRow.pointRow(); if (settingRow.editing) settingRow.changeDraft(1); else settingRow.changeSetting(1); }
                        }
                        asynchronous: true
                    }
                }
            }

            Keys.onLeftPressed: { noteKeyboardInput();
                if (editing) changeDraft(-1);
                else { sfxNav.play(); pagelist.forceActiveFocus(); }
            }
            Keys.onRightPressed: { noteKeyboardInput(); if (editing) changeDraft(1); }
            Keys.onUpPressed: { noteKeyboardInput(); if (editing) event.accepted = true; else event.accepted = false; }
            Keys.onDownPressed: { noteKeyboardInput(); if (editing) event.accepted = true; else event.accepted = false; }
            Keys.onPressed: { noteKeyboardInput();
                if (api.keys.isAccept(event)) {
                    event.accepted = true;
                    if (!event.isAutoRepeat) acceptSetting();
                } else if (editing && api.keys.isCancel(event)) {
                    event.accepted = true;
                    if (!event.isAutoRepeat) { editing = false; sfxBack.play(); }
                }
            }
        }

        Keys.onUpPressed: { noteKeyboardInput();
            sfxNav.play();
            if (currentIndex <= 0) {
                if (root.tabsLayout) pagelist.forceActiveFocus();
                else root.focusBackButton(true);
            } else decrementCurrentIndex();
        }
        Keys.onDownPressed: { noteKeyboardInput(); sfxNav.play(); incrementCurrentIndex() }
        Keys.onPressed: { noteKeyboardInput();
            if (api.keys.isCancel(event)) {
                event.accepted = true;
                if (!event.isAutoRepeat) backToPlatformBar();
            }
        }
    }

    PointerScrollBar {
        view: settingsList
        x: root.tabsLayout ? vpx(4) : settingsList.x - vpx(15)
        y: settingsList.y
        width: root.tabsLayout ? Math.max(vpx(14), globalMargin - vpx(8)) : vpx(14)
        height: Math.max(0, settingsList.height - helpMargin)
    }

    PointerScrollBar {
        view: pagelist
        x: vpx(4)
        y: pagelist.y
        width: Math.max(vpx(12), globalMargin - vpx(8))
        height: Math.max(0, pagelist.height - helpMargin)
        enabled: !root.tabsLayout && visible
    }

    ScrollFade { id: contentFade; view: settingsList; selectionPadding: vpx(4) }

    // Pulsanti della barra comandi
    ListModel {
        id: settingsHelpModel
        ListElement { name: "Select / change"; button: "accept" }

        ListElement {
            name: "Back"
            button: "cancel"
        }
    }

    ListModel {
        id: editHelpModel
        ListElement { name: "Cancel edit"; button: "cancel" }
        ListElement { name: "Save"; button: "accept" }
    }
    onActiveFocusChanged: { if (activeFocus) currentHelpbarModel = settingsHelpModel; }

}
