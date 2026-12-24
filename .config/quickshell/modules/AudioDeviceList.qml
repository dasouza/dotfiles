import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import qs
import qs.services

// Output or input devices to choose from; the one in use is outlined. Click to switch.
ColumnLayout {
    id: list

    property var devices: []
    property PwNode current: null

    spacing: 4

    Repeater {
        model: ScriptModel {
            values: list.devices
        }

        Rectangle {
            id: row
            required property var modelData
            readonly property bool selected: modelData === list.current

            Layout.fillWidth: true
            implicitHeight: rowContent.implicitHeight + 12
            radius: 8
            color: selected || rowHover.hovered ? Theme.background : "transparent"
            border.color: selected ? Theme.accent : Theme.track
            border.width: selected || rowHover.hovered ? 1 : 0

            HoverHandler {
                id: rowHover
                cursorShape: Qt.PointingHandCursor
            }
            TapHandler {
                onTapped: Audio.select(row.modelData)
            }

            RowLayout {
                id: rowContent
                anchors.fill: parent
                anchors.margins: 6
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                spacing: 10

                Text {
                    text: String.fromCodePoint(Audio.deviceGlyph(row.modelData))
                    color: row.selected ? Theme.accent : Theme.textDim
                    font.family: Theme.font
                    font.pixelSize: Theme.barFontSize + 2
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    Text {
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        text: Audio.deviceName(row.modelData)
                        color: Theme.text
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSize
                        font.bold: row.selected
                    }
                    Text {
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        text: Audio.deviceKind(row.modelData)
                        color: row.selected ? Theme.accent : Theme.textDim
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSize - 3
                    }
                }
                Text {
                    visible: row.selected
                    text: String.fromCodePoint(0xf012c)
                    color: Theme.accent
                    font.family: Theme.font
                    font.pixelSize: Theme.barFontSize
                }
            }
        }
    }
}
