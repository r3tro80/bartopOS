// bartopOS — sfumature della griglia con il focus in primo piano.
// GPL-3.0-or-later.
import QtQuick 2.7
import "../Global"

Item {
    id: fade

    property var view
    // Coordinate della viewport rispetto alla pagina, non al contenuto scorrevole.
    property rect viewport: Qt.rect(0, 0, 0, 0)
    property bool topFadeEnabled: true
    property real topFadeHeight: vpx(72)
    property real bottomFadeHeight: vpx(72)
    property real topFadeStrength: 1
    property bool animateTopFade: true
    // In Home le singole raccolte disegnano il loro piano interno;
    // il gradiente comune resta dietro di loro, senza cambiare col focus.
    property int layerZ: 5
    property var protectedRow: null
    // Il pannello List ha il proprio gradiente; non sommarlo a quello laterale.
    property real rightPanelStart: width
    property real rightPanelEnd: width
    readonly property real footerInset: Math.max(0, height - viewport.y - viewport.height)

    anchors.fill: parent

    // Il gradiente della guida continua nei margini laterali e sotto la
    // viewport. Le tre aree sono disgiunte: non si sommano due sfumature.
    Item {
        width: Math.max(0, fade.viewport.x)
        height: fade.height
        clip: true
        HelpFade {}
    }

    Item {
        x: fade.viewport.x + fade.viewport.width
        width: Math.max(0, fade.rightPanelStart - x)
        height: fade.height
        clip: true
        HelpFade {}
    }

    Item {
        x: fade.rightPanelEnd
        width: Math.max(0, fade.width - x)
        height: fade.height
        clip: true
        HelpFade {}
    }

    Item {
        x: fade.viewport.x
        y: fade.viewport.y + fade.viewport.height
        width: fade.viewport.width
        height: Math.max(0, fade.height - y)
        clip: true
        HelpFade {}
    }

    // Nella griglia il gradiente si trova tra i delegate (z=5);
    // nella Home è dietro le raccolte, che hanno il proprio piano interno.
    // La posizione compensa lo scorrimento del contentItem: il gradiente
    // resta fermo rispetto allo schermo, senza duplicare immagini o player.
    Item {
        id: viewportFade
        parent: fade.view ? fade.view.contentItem : null
        x: fade.view ? fade.view.contentX : 0
        y: fade.view ? fade.view.contentY : 0
        width: fade.view ? fade.view.width : 0
        height: fade.view ? fade.view.height : 0
        z: fade.layerZ

        visible: fade.visible
        // Nella Home la riga attiva ha il suo piano interno. Escludi
        // la sua fascia dal piano generale, senza sommare le opacità.
        readonly property real holeTop: fade.protectedRow ?
            Math.max(0, Math.min(height, fade.protectedRow.y - fade.view.contentY)) : height
        readonly property real holeBottom: fade.protectedRow ?
            Math.max(holeTop, Math.min(height, fade.protectedRow.y - fade.view.contentY +
                fade.protectedRow.height)) : height

        Repeater {
            model: fade.protectedRow ? 2 : 1
            Item {
                id: band
                y: index === 0 ? 0 : viewportFade.holeBottom
                width: viewportFade.width
                height: index === 0 ? viewportFade.holeTop : viewportFade.height - y
                clip: true

                // Tutte le fasce usano coordinate dello schermo, non
                // quelle della riga; la sfumatura non cambia col focus.
                Item {
                    y: -band.y
                    width: band.width
                    height: viewportFade.height
                    Rectangle {
                        anchors.top: parent.top
                        width: parent.width
                        height: Math.max(0, Math.min(fade.topFadeHeight, parent.height / 2))
                        visible: !!fade.view && fade.view.count > 0 && height > 0
                        opacity: fade.topFadeEnabled ? fade.topFadeStrength : 0
                        Behavior on opacity { enabled: fade.animateTopFade; NumberAnimation { duration: 150 } }
                        gradient: Gradient {
                            GradientStop { position: 0; color: theme.main }
                            GradientStop { position: 1; color: "transparent" }
                        }
                    }
                    HelpFade {
                        anchors.bottomMargin: -fade.footerInset
                    }
                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: Math.max(0, Math.min(fade.bottomFadeHeight, parent.height / 2))
                        visible: helpMargin === 0 && !!fade.view && fade.view.count > 0 && height > 0
                        gradient: Gradient {
                            GradientStop { position: 0; color: "transparent" }
                            GradientStop { position: 1; color: theme.footer }
                        }
                    }
                }
            }
        }
    }
}
