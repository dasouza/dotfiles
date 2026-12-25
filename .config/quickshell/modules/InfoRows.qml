import QtQuick
import QtQuick.Layouts
import qs

// Card with a label and a value per line. `rows` is [[label, value], ...]; empty values are left
// out, and several values joined with " | " are shown separated by commas.
PanelCard {
    id: info

    property var rows: []
    readonly property var shown: rows.filter(r => r[1])

    visible: shown.length > 0
    spacing: 6

    Repeater {
        model: info.shown

        RowLayout {
            id: line
            required property var modelData

            Layout.fillWidth: true
            spacing: 14

            CapsLabel {
                Layout.preferredWidth: 76
                text: line.modelData[0]
            }
            SansText {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
                text: String(line.modelData[1]).split(" | ").join(", ")
                font.pixelSize: 13
                font.weight: Font.Medium
            }
        }
    }
}
