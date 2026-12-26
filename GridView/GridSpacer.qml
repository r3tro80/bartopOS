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
import "../utils.js" as Utils

Item {
    id: root
    property var collection
    property bool samplingEnabled: false
    property var committedCollection: null
    property real ratio: 1.5
    property bool ready: false
    property bool initialized: false
    property bool building: false
    property var probes: []

    // Una nuova richiesta invalida la precedente prima di creare immagini.
    // Nessuna misura transitoria viene pubblicata alla GridView.
    function begin() {
        ready = false;
        committedCollection = null;
        building = true;
        var old = probes;
        probes = [];
        for (var i = 0; i < old.length; i++) old[i].destroy();
        if (samplingEnabled) {
            var sources = Utils.boxArtProbeSources(collection);
            var pending = [];
            for (var j = 0; j < sources.length; j++) {
                var probe = probeComponent.createObject(root, { source: sources[j] });
                if (probe) pending.push(probe);
            }
            probes = pending;
        }
        building = false;
        finishIfReady();
    }

    // Tutti i campioni devono essere risolti o falliti. Il ratio è un
    // risultato unico per piattaforma, non un binding alle dimensioni Image.
    function finishIfReady() {
        if (!initialized || building || ready || !samplingEnabled) return;
        var ratios = [];
        for (var i = 0; i < probes.length; i++) {
            var probe = probes[i];
            if (probe.status === Image.Loading || probe.status === Image.Null) return;
            if (probe.status === Image.Ready) {
                if (probe.paintedWidth <= 0 || probe.paintedHeight <= 0) return;
                ratios.push(probe.paintedHeight / probe.paintedWidth);
            }
        }
        ratio = Utils.boxArtCellRatio(ratios);
        committedCollection = collection;
        ready = true;
    }

    onCollectionChanged: if (initialized) begin()
    onSamplingEnabledChanged: if (initialized) begin()
    Component.onCompleted: { initialized = true; begin(); }

    Component {
        id: probeComponent
        Image {
            visible: false
            width: 96
            height: 96
            sourceSize: Qt.size(96, 96)
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            onStatusChanged: root.finishIfReady()
            onPaintedWidthChanged: root.finishIfReady()
            onPaintedHeightChanged: root.finishIfReady()
        }
    }
}
