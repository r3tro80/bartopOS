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

FocusScope {
    id: root

    property var collectionData
    property int itemWidth: vpx(150)
    property int itemHeight: itemWidth*1.5
    property alias currentIndex: collectionList.currentIndex
    property alias savedIndex: collectionList.savedIndex
    property alias title: collectiontitle.text
    property alias model: collectionList.model
    property alias delegate: collectionList.delegate
    property alias collectionList: collectionList
    property bool showInactiveTitles: true
    property bool boxArt: false
    property real topInset: 0
    property var collectionModel
    // Solo le raccolte Home abilitano l'avvio diretto.
    property bool launchOnSelect: false
    // Le raccolte correlate conservano le preferenze delle miniature Grid.
    property bool homeContext: false
    readonly property color collectionFavoriteColor: homeContext ? theme.focusBorder : theme.accent

    // Solo la Home abilita il gradiente tra i delegate delle raccolte.
    // Le raccolte di GameView conservano il comportamento precedente.
    property var verticalFadeView: null
    property bool verticalFadeActive: false
    property real verticalFadeFooterInset: 0

    signal activate(int activeIndex)
    signal activateSelected
    signal listHighlighted

    // Attiva la selezione reale della riga, anche se il delegate corrente
    // non è ancora stato creato: l'indice è indipendente dal focus grafico.
    function focusCurrentGame() {
        if (!root.enabled || collectionList.count <= 0) return false;
        var index = collectionList.currentIndex;
        if (index < 0 || index >= collectionList.count) index = collectionList.savedIndex;
        collectionList.currentIndex = Math.max(0, Math.min(index, collectionList.count - 1));
        collectionList.forceActiveFocus();
        return true;
    }

    // Selezione della riga prima dell'indice, anche quando era inattiva.
    function pointGame(index) {
        if (!collectionList.activeFocus || collectionList.currentIndex !== index) {
            collectionList.savedIndex = index;
            if (!collectionList.activeFocus) listHighlighted();
            collectionList.forceActiveFocus();
            collectionList.currentIndex = index;
        }
    }

    // Risolve il gioco nel modello della riga prima di salvare o avviare.
    function activateGame() {
        var game = collectionModel ? collectionModel.currentGame(collectionList.currentIndex) : null;
        if (!game) return;
        activateSelected();
        if (launchOnSelect) {
            sfxAccept.play();
            launchGame(game);
        } else {
            gameDetails(game);
        }
    }

    Text {
        id: collectiontitle

        text: collectionData ? collectionData.name : ""
        font.family: subtitleFont.name
        font.pixelSize: vpx(18)
        font.bold: true
        // Il titolo della riga Home attiva rimane fuori dal piano di fade.
        color: root.homeContext && root.verticalFadeActive ? theme.focusBorder : theme.text
        opacity: root.homeContext ? (root.verticalFadeActive ? 1 : 0.2) : (root.focus ? 1 : 0.2)
        z: root.homeContext && root.verticalFadeActive ? 20 : 0
        anchors { top: parent.top; topMargin: root.topInset; left: parent.left; leftMargin: vpx(10) }
    }

    PointerScrollBar {
        view: collectionList
        horizontal: true
        x: 0
        y: root.height - mouseScrollSpace
        width: root.width
        height: mouseScrollSpace
    }

    ListView {
        id: collectionList

        // Nessun trascinamento nativo; tastiera e puntatore usano gli stessi indici.
        interactive: false
        keyNavigationEnabled: true

        focus: root.focus
        anchors {
            top: collectiontitle.bottom; topMargin: vpx(10)
            left: parent.left;
            right: parent.right;
            bottom: parent.bottom; bottomMargin: mouseScrollSpace
        }
        spacing: vpx(5)
        orientation: ListView.Horizontal
        preferredHighlightBegin: vpx(0)
        preferredHighlightEnd: parent.width - vpx(60)
        highlightRangeMode: ListView.ApplyRange
        snapMode: ListView.SnapOneItem
        highlightMoveDuration: 100
        highlight: highlightcomponent
        displayMarginEnd: itemWidth*2
        keyNavigationWraps: true

        property int savedIndex: 0
        onFocusChanged: {
            if (root.homeContext) return;
            if (focus)
                currentIndex = count ? Math.max(0, Math.min(savedIndex, count - 1)) : -1;
            else {
                if (currentIndex >= 0) savedIndex = currentIndex;
                currentIndex = -1;
            }

        }

        // La Home conserva un indice valido anche quando è attiva la barra.
        // Le righe di Game Details mantengono il comportamento precedente.
        currentIndex: (root.homeContext || focus) && count ? Math.max(0, Math.min(savedIndex, count - 1)) : -1
        onCurrentIndexChanged: {
            if (root.homeContext && activeFocus && currentIndex >= 0) savedIndex = currentIndex;
        }
        onCountChanged: {
            if (root.homeContext && (currentIndex < 0 || currentIndex >= count))
                currentIndex = count ? Math.max(0, Math.min(savedIndex, count - 1)) : -1;
        }
        Component.onCompleted: if (count) positionViewAtIndex(Math.max(0, Math.min(savedIndex, count - 1)), ListView.Visible)

        model: collectionModel && collectionModel.games ? collectionModel.games : api.allGames
        delegate: root.boxArt ? boxDelegate : dynamicDelegate

        Component {
            id: dynamicDelegate
            DynamicGridItem {
                favoriteColor: root.collectionFavoriteColor
                homeContext: root.homeContext
                titleViewport: collectionList
                showInactiveTitle: root.showInactiveTitles
                selected: index === collectionList.currentIndex && collectionList.activeFocus
                previewPlaying: selected && !!collectionList.highlightItem && collectionList.highlightItem.previewPlaying
                width: itemWidth
                height: itemHeight

                PointerTarget {
                    priority: 10
                    onPointed: { root.pointGame(index); }
                    onClicked: { root.pointGame(index); root.activateGame(); }
                }
                onHighlighted: {
                    collectionList.savedIndex = index;
                    collectionList.currentIndex = index;
                    listHighlighted();
                }

                onActivated: {
                    if (selected) {
                        root.activateGame();
                    } else {
                        activate(index);
                        collectionList.currentIndex = index;
                    }
                }
            }
        }

        Component {
            id: boxDelegate
            BoxArtGridItem {
                favoriteColor: root.collectionFavoriteColor
                gameData: modelData
                titleViewport: collectionList
                showInactiveTitle: root.showInactiveTitles
                selected: index === collectionList.currentIndex && collectionList.activeFocus
                width: itemWidth
                height: itemHeight
                PointerTarget {
                    priority: 10
                    onPointed: root.pointGame(index)
                    onClicked: { root.pointGame(index); root.activateGame(); }
                }
                onHighlighted: root.pointGame(index)
                onActivate: {
                    if (selected) root.activateGame();
                    else root.pointGame(index);
                }
            }
        }

        Component {
            id: highlightcomponent

            ItemHighlight {
                homeContext: root.homeContext
                boxArt: root.boxArt
                previewContext: root.verticalFadeView ? "home: " + root.title : "related: " + root.title
                width: itemWidth
                height: itemHeight
                game: collectionModel ? collectionModel.currentGame(collectionList.currentIndex) : ""
                selected: collectionList.activeFocus
                // In Home il video attivo deve essere sopra il gradiente (z=5)
                // e sotto la carta con focus (z=10).
                z: root.verticalFadeActive && selected ? 9 : 0
            }
        }

        // Il piano segue le coordinate della viewport verticale della Home,
        // anche mentre la Lista orizzontale scorre. Rimane sotto la carta attiva.
        Item {
            id: rowFade
            parent: collectionList.contentItem
            x: collectionList.contentX - root.x
            y: collectionList.contentY - collectionList.y
            width: root.verticalFadeView ? root.verticalFadeView.width : root.width
            height: root.height
            clip: true
            z: 5
            visible: !!root.verticalFadeView && root.enabled && root.verticalFadeActive

            readonly property real rowTop: root.verticalFadeView ?
                root.y - root.verticalFadeView.contentY : 0
            readonly property real pageViewportHeight: root.verticalFadeView ?
                root.verticalFadeView.height : 0
            readonly property real edgeHeight: Math.max(0, Math.min(vpx(72), pageViewportHeight / 2))

            Rectangle {
                y: -rowFade.rowTop
                width: parent.width
                height: rowFade.edgeHeight
                gradient: Gradient {
                    GradientStop { position: 0; color: theme.main }
                    GradientStop { position: 1; color: "transparent" }
                }
            }

            // Origine identica al gradiente esterno, indipendente dalla riga.
            HelpFade {
                anchors.bottomMargin: rowFade.rowTop + rowFade.height -
                    rowFade.pageViewportHeight - root.verticalFadeFooterInset
            }

            Rectangle {
                y: rowFade.pageViewportHeight - rowFade.edgeHeight - rowFade.rowTop
                width: parent.width
                height: rowFade.edgeHeight
                visible: helpMargin === 0
                gradient: Gradient {
                    GradientStop { position: 0; color: "transparent" }
                    GradientStop { position: 1; color: theme.footer }
                }
            }
        }

        Keys.onLeftPressed: { noteKeyboardInput(); sfxNav.play(); collectionList.decrementCurrentIndex() }
        Keys.onRightPressed: { noteKeyboardInput(); sfxNav.play(); collectionList.incrementCurrentIndex() }
    }

}
