// bartopOS — anteprima modale Home, GPL-3.0-or-later.
import QtQuick 2.7
import "../Global"

FocusScope {
    id: preview
    property bool opened: false
    readonly property var collections: opened ? enabledCollections(settings) : []
    visible: opened
    enabled: opened
    z: 50
    signal dismissed()

    // La preview segue l'ordine degli slot, senza caricare giochi, immagini o video.
    function enabledCollections(preferences) {
        var result = [];
        for (var i = 1; i <= 5; i++) {
            var key = "ShowcaseCollection" + i;
            if (preferences[key + "_Enabled"] !== "Yes") continue;
            var count = Number(preferences[key + "_Count"]);
            result.push({
                title: preferences[key] || "",
                format: preferences[key + "_Thumbnail"] || "Wide",
                count: isFinite(count) ? Math.max(1, Math.min(50, Math.round(count))) : 20
            });
        }
        return result;
    }

    // Mostra al massimo le miniature che entrano nella riga senza tagli.
    function visibleTileCount(count, availableWidth, tileWidth, gap) {
        if (tileWidth <= 0 || availableWidth <= 0) return 0;
        return Math.max(0, Math.min(count, Math.floor((availableWidth + gap) / (tileWidth + gap))));
    }

    function openPreview() {
        opened = true;
        forceActiveFocus();
        currentHelpbarModel = previewHelp;
    }

    function closePreview() {
        if (!opened) return;
        opened = false;
        sfxBack.play();
        dismissed();
    }

    Rectangle {
        anchors.fill: parent
        color: "#99000000"
        PointerTarget {
            priority: 90
            wheelable: true
            onClicked: preview.closePreview()
        }
    }

    Rectangle {
        id: panel
        width: Math.max(0, Math.min(preview.width - vpx(36), vpx(780)))
        height: Math.max(0, Math.min(preview.height - helpMargin - vpx(24), vpx(620)))
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(0, (preview.height - helpMargin - height) / 2)
        radius: vpx(10)
        color: theme.main
        border.color: theme.text
        border.width: Math.max(1, vpx(1))
        clip: true

        PointerTarget { priority: 99; wheelable: true }

        Text {
            id: title
            anchors.top: parent.top
            anchors.topMargin: vpx(16)
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Home page preview"
            color: theme.text
            font.family: titleFont.name
            font.pixelSize: vpx(24)
            font.bold: true
        }

        Rectangle {
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: vpx(12)
            width: vpx(34)
            height: width
            radius: height / 2
            color: "transparent"
            FocusOutline { anchors.fill: parent; focused: preview.activeFocus; cornerRadius: parent.radius }
            ThemedIcon {
                anchors.centerIn: parent
                width: vpx(19)
                height: width
                iconSource: "../assets/images/icon_back.svg"
                fillMode: Image.PreserveAspectFit
            }
            PointerTarget { priority: 100; onClicked: preview.closePreview() }
        }

        Item {
            id: area
            anchors.top: title.bottom
            anchors.topMargin: vpx(16)
            anchors.bottom: parent.bottom
            anchors.bottomMargin: vpx(20)
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.max(0, Math.min(panel.width - vpx(40), vpx(540)))

            Text {
                anchors.centerIn: parent
                visible: preview.collections.length === 0
                text: "No collections enabled"
                color: theme.text
                font.family: subtitleFont.name
                font.pixelSize: vpx(18)
            }

            Column {
                id: rows
                width: parent.width
                anchors.centerIn: parent
                spacing: vpx(7)

                Repeater {
                    model: preview.collections
                    Item {
                        id: shelf
                        property var collection: modelData
                        width: rows.width
                        height: Math.max(0, Math.min(vpx(88),
                            (area.height - Math.max(0, preview.collections.length - 1) * rows.spacing) /
                            Math.max(1, preview.collections.length)))
                        readonly property real ratio: collection.format === "Wide" ? 1 / Math.max(0.01, Number(settings.WideRatio)) :
                            collection.format === "Square" ? 1 : Math.max(0.01, Number(settings.TallRatio))
                        readonly property real tileHeight: Math.max(0, Math.min(vpx(54), height - shelfTitle.height - vpx(5)))
                        readonly property real tileWidth: Math.min(width, tileHeight * ratio)

                        Text {
                            id: shelfTitle
                            width: parent.width
                            text: shelf.collection.title
                            color: theme.text
                            font.family: subtitleFont.name
                            font.pixelSize: vpx(16)
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        Row {
                            id: tiles
                            anchors.top: shelfTitle.bottom
                            anchors.topMargin: vpx(5)
                            spacing: vpx(4)
                            Repeater {
                                model: preview.visibleTileCount(shelf.collection.count, shelf.width, shelf.tileWidth, tiles.spacing)
                                Rectangle {
                                    width: shelf.tileWidth
                                    height: shelf.tileWidth / shelf.ratio
                                    radius: vpx(4)
                                    color: ["#304e68", "#754536", "#315c50", "#555477"][index % 4]
                                    Rectangle {
                                        visible: shelf.collection.format === "Box Art"
                                        anchors.fill: parent
                                        anchors.margins: vpx(3)
                                        color: "transparent"
                                        border.color: theme.mediaBorder
                                        opacity: 0.6
                                        border.width: vpx(1)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    ListModel {
        id: previewHelp
        ListElement { name: "Back"; button: "cancel" }
        ListElement { name: "Close preview"; button: "accept" }
    }

    Keys.onPressed: {
        noteKeyboardInput();
        event.accepted = true;
        if (api.keys.isCancel(event) || api.keys.isAccept(event)) {
            if (!event.isAutoRepeat) closePreview();
        }
    }
}
