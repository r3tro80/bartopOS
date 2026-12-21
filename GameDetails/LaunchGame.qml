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
    id: loading

    property bool active: false
    signal cancelRequested()
    signal readyToLaunch()

    visible: active || veil.opacity > 0
    enabled: active

    // Stesso componente del salto alfabetico: entra in penombra, poi nero.
    LetterOverlay {
        id: veil
        color: "black"
        messageColor: "white"
        message: "Loading..."
        subtitle: "Please wait"
        messageSize: vpx(56)
        messageOpacity: 0
    }

    onActiveChanged: {
        transition.stop();
        recover.stop();
        if (active) {
            veil.opacity = 0;
            veil.messageOpacity = 0;
            transition.start();
        } else {
            recover.start();
        }
    }

    SequentialAnimation {
        id: transition
        ParallelAnimation {
            NumberAnimation { target: veil; property: "opacity"; from: 0; to: 0.82; duration: 240 }
            NumberAnimation { target: veil; property: "messageOpacity"; from: 0; to: 1; duration: 220 }
        }
        PauseAnimation { duration: 450 }
        ParallelAnimation {
            NumberAnimation { target: veil; property: "opacity"; to: 1; duration: 300 }
            NumberAnimation { target: veil; property: "messageOpacity"; to: 0; duration: 300 }
        }
        // Un frame di margine prima che Pegasus trasferisca il controllo.
        PauseAnimation { duration: 50 }
        ScriptAction { script: { if (loading.active) loading.readyToLaunch(); } }
    }

    NumberAnimation {
        id: recover
        target: veil
        property: "opacity"
        to: 0
        duration: 200
    }

    // Nessuna pressione ripetuta può lanciare il gioco una seconda volta.
    Keys.onPressed: {
        event.accepted = true;
        if (api.keys.isCancel(event) && !event.isAutoRepeat) cancelRequested();
    }
    Keys.onReleased: event.accepted = true
}
