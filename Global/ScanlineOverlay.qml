// bartopOS — texture scanline condivisa per gli sfondi, GPL-3.0-or-later.
import QtQuick 2.7

Image {
    anchors.fill: parent
    source: visible ? "../assets/images/scanlines_v3.png" : ""
    fillMode: Image.Stretch
    asynchronous: true
    smooth: true
    opacity: 0.2
}
