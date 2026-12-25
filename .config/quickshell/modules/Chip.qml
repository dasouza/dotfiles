import QtQuick
import qs

// Small rounded count badge.
Rectangle {
    id: chip

    property var label
    property color fill: Theme.track
    property color ink: Theme.text
    property int size: Theme.fontSize - 3

    implicitWidth: Math.max(chipText.implicitWidth + size + 2, 20)
    implicitHeight: Math.max(20, size + 12)
    radius: height / 2
    color: fill

    Text {
        id: chipText
        anchors.centerIn: parent
        text: chip.label
        color: chip.ink
        font.family: Theme.font
        font.pixelSize: chip.size
    }
}
