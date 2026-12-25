import QtQuick
import QtQuick.Layouts
import qs

// The big line of a panel, "Friday → 25", with a note below it and a caption at the right end.
// Without a `value` only the first part shows. Long names get a smaller size, then an ellipsis.
ColumnLayout {
    id: headline

    property string lead
    property string value
    property color valueColor: Theme.accent
    property string note
    property string side
    readonly property int size: lead.length + value.length > 16 ? 26 : 38

    Layout.fillWidth: true
    spacing: 2

    RowLayout {
        Layout.fillWidth: true
        spacing: 10

        BigText {
            Layout.fillWidth: true
            Layout.maximumWidth: Math.ceil(implicitWidth)
            text: headline.lead
            font.pixelSize: headline.size
        }
        BigText {
            visible: headline.value !== ""
            text: "→"
            color: headline.valueColor
            font.pixelSize: headline.size * 0.8
        }
        BigText {
            visible: headline.value !== ""
            text: headline.value
            color: headline.valueColor
            font.pixelSize: headline.size
        }
        Item {
            Layout.fillWidth: true
        }
    }
    RowLayout {
        Layout.fillWidth: true
        spacing: 10

        Rectangle {
            implicitWidth: 28
            implicitHeight: 5
            radius: 2.5
            color: headline.valueColor
        }
        SansText {
            Layout.fillWidth: true
            text: headline.note
            color: Theme.textDim
        }
        CapsLabel {
            visible: text !== ""
            text: headline.side
        }
    }
}
