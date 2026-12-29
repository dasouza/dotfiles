// Icon and text under the date on the wallpaper. `unit` is the screen height.
import QtQuick
import qs

Row {
    id: root

    required property real unit
    property string icon
    property string text
    property color color: Theme.textDim

    topPadding: 10
    leftPadding: 10
    spacing: 10

    Text {
        anchors.verticalCenter: label.verticalCenter
        text: root.icon
        color: root.color
        font.family: Theme.font
        font.pixelSize: Math.round(root.unit * 0.02)
    }
    Text {
        id: label
        text: root.text
        color: root.color
        font.family: Theme.sans
        font.pixelSize: Math.round(root.unit * 0.017)
        font.weight: Font.DemiBold
    }
}
