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
import QtMultimedia 5.9
import "../Global"

FocusScope {
    id: root

    signal close
    signal platformRequested()
    property var mediaModel: []
    property string gameTitle: ""
    property int mediaIndex: -1

    // Visibilità del GameView sottostante (0 = nascosto, 1 = visibile).
    // Modificare questo valore per sperimentare l'intensità dello sfondo.
    property real backgroundVisibility: 0.15
    readonly property color backdropColor: theme.main
    readonly property real backgroundAlpha: 1 - Math.max(0, Math.min(1, backgroundVisibility))
    readonly property int mediaCount: mediaModel ? mediaModel.length : 0
    readonly property bool isVideo: mediaIndex >= 0 && mediaIndex < mediaCount &&
                                    isVideoPath(mediaModel[mediaIndex])
    readonly property int visibleCount: Math.min(mediaCount, Math.max(1,
        Math.min(5, Math.floor((width - globalMargin * 2 - vpx(70)) / vpx(105)))))
    // La finestra può essere esplorata senza cambiare il media in riproduzione.
    property int browsedStart: -1
    readonly property int firstVisible: browsedStart < 0 ?
        thumbnailStart(mediaIndex, mediaCount, visibleCount) :
        Math.max(0, Math.min(browsedStart, mediaCount - visibleCount))
    readonly property real scrollSpace: settings.EnableMouse === "Yes" &&
        visibleCount > 0 && mediaCount > visibleCount ? vpx(18) : 0
    onScrollSpaceChanged: if (scrollSpace === 0) browsedStart = -1
    onMediaModelChanged: browsedStart = -1
    onVisibleCountChanged: browsedStart = -1

    // Mantiene una finestra di miniature limitata, anche per raccolte molto lunghe.
    function thumbnailStart(index, count, slots) {
        return Math.max(0, Math.min(Math.max(0, count - slots), index - Math.floor(slots / 2)));
    }

    // Sposta la finestra di miniature per indici interi, senza avviare altri video.
    function scrollThumbnails(position) {
        if (visibleCount <= 0 || mediaCount <= visibleCount) return;
        browsedStart = Math.max(0, Math.min(mediaCount - visibleCount, Math.round(position)));
    }

    function activateContent() {
        mediaNavigation.forceActiveFocus();
    }

    function openAt(index) {
        if (index < 0 || index >= mediaCount) return;
        browsedStart = -1;
        mediaIndex = index;
        activateContent();
    }

    function stepMedia(direction) {
        if (mediaCount < 2) return;
        // Se il mouse ha portato fuori vista la selezione, riprendi dalla finestra visibile.
        if (browsedStart >= 0 && (mediaIndex < firstVisible || mediaIndex >= firstVisible + visibleCount))
            mediaIndex = direction > 0 ? firstVisible : firstVisible + visibleCount - 1;
        else
            mediaIndex = (mediaIndex + direction + mediaCount) % mediaCount;
        browsedStart = -1;
        sfxNav.play();
    }

    function isVideoPath(path) {
        return /\.(mp4|webm)([?#].*)?$/i.test(String(path || ""));
    }

    // Nessun blur o effetto GPU aggiuntivo; il fondo si raccorda alla barra
    // superiore e al nero della guida, senza interrompere il GameView sottostante.
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: root.backdropColor }
            GradientStop {
                position: 0.17
                color: Qt.rgba(root.backdropColor.r, root.backdropColor.g,
                              root.backdropColor.b, root.backgroundAlpha)
            }
            GradientStop {
                position: 0.76
                color: theme.light ? Qt.rgba(0.94, 0.94, 0.95, root.backgroundAlpha) : Qt.rgba(0.06, 0.07, 0.09, root.backgroundAlpha)
            }
            GradientStop {
                position: 1
                color: Qt.rgba(theme.light ? 0.91 : 0, theme.light ? 0.92 : 0, theme.light ? 0.93 : 0, settings.HideButtonHelp === "No" ? 1 : root.backgroundAlpha)
            }
        }
    }

    // La guida è sfumata dietro le miniature.
    HelpFade {}

    Item {
        id: header
        anchors { top: parent.top; left: parent.left; right: parent.right }
        height: vpx(54)

        Text {
            anchors { left: parent.left; leftMargin: globalMargin; right: backButton.left; rightMargin: vpx(18) }
            anchors.verticalCenter: parent.verticalCenter
            text: root.gameTitle
            color: theme.text
            font.family: titleFont.name
            font.bold: true
            font.pixelSize: vpx(25)
            elide: Text.ElideRight
        }

        Item {
            id: backButton
            PointerTarget {
                priority: 25
                onPointed: { backButton.forceActiveFocus(); }
                onClicked: { root.close(); }
            }
            anchors.right: parent.right
            anchors.rightMargin: globalMargin
            anchors.verticalCenter: parent.verticalCenter
            width: vpx(34)
            height: width

            ThemedIcon {
                anchors.centerIn: parent
                width: vpx(19)
                height: width
                iconSource: "../assets/images/icon_back.svg"
                fillMode: Image.PreserveAspectFit
                asynchronous: true
            }
            FocusOutline {
                anchors.fill: parent
                focused: backButton.activeFocus
                cornerRadius: width / 2
            }
            Keys.onUpPressed: { noteKeyboardInput(); root.platformRequested() }
            Keys.onDownPressed: { noteKeyboardInput(); mediaNavigation.forceActiveFocus() }
            Keys.onLeftPressed: { noteKeyboardInput(); mediaNavigation.forceActiveFocus() }
            Keys.onRightPressed: { noteKeyboardInput(); mediaNavigation.forceActiveFocus() }
        }
    }

    Item {
        id: mediaNavigation
        PointerTarget {
            priority: 20
            hoverable: false
            clickable: false
            wheelable: true
            onScrolled: { mediaNavigation.forceActiveFocus(); root.stepMedia(direction); }
        }
        anchors.fill: parent
        focus: true

        Item {
            id: stage
            anchors {
                top: parent.top; topMargin: header.height + vpx(8)
                bottom: thumbnailBar.top; bottomMargin: vpx(14)
                left: parent.left; leftMargin: globalMargin + vpx(36)
                right: parent.right; rightMargin: globalMargin + vpx(36)
            }

            Image {
                id: artwork
                anchors.fill: parent
                source: root.visible && !root.isVideo && root.mediaIndex >= 0 &&
                        root.mediaIndex < root.mediaCount ? root.mediaModel[root.mediaIndex] : ""
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                sourceSize: Qt.size(Math.max(1, width), Math.max(1, height))
                smooth: true
            }

            PreviewPlayer {
                id: mediaPreview
                contextLabel: "media gallery"
                trackBounds: true
                anchors.fill: parent
                // Il video scelto resta in riproduzione finché la galleria è aperta.
                // Il focus di Back e della barra sistemi non cambia il media attivo.
                requested: root.enabled && root.visible && root.isVideo
                mediaSource: root.isVideo ? root.mediaModel[root.mediaIndex] : ""
                fillMode: VideoOutput.PreserveAspectFit
                muted: false
                loop: false
                delay: 100
            }

            // Contorno sul contenuto dipinto, non sull'intero spazio disponibile.
            Rectangle {
                readonly property rect bounds: root.isVideo ? mediaPreview.paintedRect :
                    Qt.rect((stage.width - artwork.paintedWidth) / 2,
                            (stage.height - artwork.paintedHeight) / 2,
                            artwork.paintedWidth, artwork.paintedHeight)
                visible: bounds.width > 0 && bounds.height > 0 &&
                         (root.isVideo ? mediaPreview.ready : artwork.status === Image.Ready)
                x: bounds.x - border.width
                y: bounds.y - border.width
                width: bounds.width + border.width * 2
                height: bounds.height + border.width * 2
                radius: 0
                color: "transparent"
                border.color: theme.mediaBorder
                border.width: Math.max(1, vpx(2))
            }

            Text {
                anchors.centerIn: parent
                visible: root.isVideo && !mediaPreview.ready ||
                         (!root.isVideo && artwork.status === Image.Error) || root.mediaCount === 0
                text: root.mediaCount === 0 ? "No media" : root.isVideo ?
                      (mediaPreview.failed ? "Video unavailable" : "Video") : "Image unavailable"
                color: theme.text
                font.family: subtitleFont.name
                font.pixelSize: vpx(20)
            }
        }

        // Frecce di navigazione e miniature reali; i video usano una sola icona
        // statica, non viene istanziato un player aggiuntivo per ogni miniatura.
        Row {
            id: thumbnailBar
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: helpMargin + vpx(12) + root.scrollSpace
            spacing: vpx(10)
            height: Math.min(vpx(76), Math.max(vpx(36), root.height * 0.12))
            visible: root.mediaCount > 0

            Item {
                width: vpx(22)
                height: parent.height
                opacity: root.mediaCount > 1 ? 1 : 0
                PointerTarget {
                    priority: 25
                    hoverable: false
                    onClicked: { mediaNavigation.forceActiveFocus(); root.stepMedia(-1); }
                }
                ThemedIcon {
                    anchors.centerIn: parent
                    width: vpx(16)
                    height: vpx(20)
                    iconSource: "../assets/images/icon_scroll_arrow.svg"
                    fillMode: Image.PreserveAspectFit
                    rotation: 180
                    asynchronous: true
                }
            }

            Repeater {
                model: root.visible && root.enabled ? root.visibleCount : 0
                Item {
                    id: thumb
                    PointerTarget {
                        priority: 25
                        onPointed: { mediaNavigation.forceActiveFocus(); }
                        onClicked: { mediaNavigation.forceActiveFocus(); root.openAt(thumb.mediaNumber); }
                    }
                    readonly property int mediaNumber: root.firstVisible + index
                    readonly property string path: String(root.mediaModel[mediaNumber] || "")
                    readonly property bool video: root.isVideoPath(path)
                    readonly property bool selected: mediaNumber === root.mediaIndex
                    width: Math.min(vpx(120), Math.max(vpx(32),
                        (root.width - 2 * globalMargin - vpx(64) -
                         Math.max(0, root.visibleCount - 1) * thumbnailBar.spacing) /
                        Math.max(1, root.visibleCount)))
                    height: thumbnailBar.height

                    Rectangle {
                        anchors.fill: parent
                        color: theme.secondary
                    }
                    ThemedIcon {
                        anchors.fill: parent
                        anchors.margins: vpx(4)
                        tintColor: theme.text
                        tintEnabled: thumb.video
                        iconSource: thumb.video ? "../assets/images/icon_mediaplayer.svg" : thumb.path
                        sourceSize: Qt.size(Math.max(1, width), Math.max(1, height))
                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
                        opacity: thumb.selected ? 1 : 0.65
                    }
                    FocusOutline {
                        anchors.fill: parent
                        anchors.margins: vpx(1)
                        focused: thumb.selected && mediaNavigation.activeFocus
                        cornerRadius: 0
                        z: 2
                    }
                }
            }

            Item {
                width: vpx(22)
                height: parent.height
                opacity: root.mediaCount > 1 ? 1 : 0
                PointerTarget {
                    priority: 25
                    hoverable: false
                    onClicked: { mediaNavigation.forceActiveFocus(); root.stepMedia(1); }
                }
                ThemedIcon {
                    anchors.centerIn: parent
                    width: vpx(16)
                    height: vpx(20)
                    iconSource: "../assets/images/icon_scroll_arrow.svg"
                    fillMode: Image.PreserveAspectFit
                    rotation: 0
                    asynchronous: true
                }
            }
        }

        // L'impugnatura copre solo le miniature, non i triangoli laterali.
        PointerScrollBar {
            anchors.horizontalCenter: thumbnailBar.horizontalCenter
            anchors.top: thumbnailBar.bottom
            width: Math.max(0, thumbnailBar.width - 2 * (vpx(22) + thumbnailBar.spacing))
            height: root.scrollSpace
            horizontal: true
            discrete: true
            discreteExtent: root.mediaCount
            discreteViewport: root.visibleCount
            discretePosition: root.firstVisible
            galleryDragAllowed: true
            onPositionRequested: root.scrollThumbnails(position)
        }

        Keys.onLeftPressed: { noteKeyboardInput(); root.stepMedia(-1) }
        Keys.onRightPressed: { noteKeyboardInput(); root.stepMedia(1) }
        Keys.onUpPressed: { noteKeyboardInput(); backButton.forceActiveFocus() }
        Keys.onDownPressed: { noteKeyboardInput(); event.accepted = true }
    }

    // Il tasto Indietro e la conferma mantengono il comportamento precedente.
    Keys.onPressed: { noteKeyboardInput();
        if (api.keys.isCancel(event) || api.keys.isAccept(event)) {
            event.accepted = true;
            if (!event.isAutoRepeat) close();
        }
    }

    ListModel {
        id: mediaviewHelpModel
        ListElement { name: "Back"; button: "cancel" }
    }

    onActiveFocusChanged: {
        if (activeFocus) currentHelpbarModel = mediaviewHelpModel;
    }
}
