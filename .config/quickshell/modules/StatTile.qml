import QtQuick
import QtQuick.Layouts
import qs

// Small tile for the panels (battery, Wi-Fi, Ethernet): optional icon + label on top, value below.
Rectangle {
    id: tile
    property int glyph
    property string label
    property string value

    Layout.fillWidth: true
    Layout.preferredWidth: 1
    implicitHeight: statCol.implicitHeight + 22
    radius: 16
    color: Theme.surface

    ColumnLayout {
        id: statCol
        anchors.fill: parent
        anchors.margins: 11
        spacing: 3

        CapsLabel {
            Layout.fillWidth: true
            text: (tile.glyph ? String.fromCodePoint(tile.glyph) + " " : "") + tile.label
        }
        SansText {
            Layout.fillWidth: true
            text: tile.value
            font.pixelSize: 15
            font.weight: Font.Bold
        }
    }
}
