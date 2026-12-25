import QtQuick
import qs

// Bar icon with an optional text (level, count) beside it; the icon is a bit larger than the text.
Item {
    id: item

    property int glyph
    property string label
    property color color: Theme.text

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 7

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: String.fromCodePoint(item.glyph)
            color: item.color
            font.family: Theme.font
            font.pixelSize: Theme.barIconSize
        }
        Text {
            visible: text !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: item.label
            color: item.color
            font.family: Theme.font
            font.pixelSize: Theme.barFontSize
        }
    }
}
