import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import qs
import qs.services

// Hover card for the volume and mic icons, in the style of the Bluetooth card: output level and
// devices, a slider per app that is playing, then the mic with a live level and who is using it.
HoverPopup {
    id: popup

    edge: Edges.Right
    onOpenChanged: Audio.cardOpen = open

    readonly property string recorders: [...new Set(Audio.recording.map(n => Audio.appName(n)))].join(", ")

    // Reading a Bluetooth mic can drop the headset into its low quality call mode, so those get no meter.
    PwNodePeakMonitor {
        id: micPeak
        node: Audio.source
        enabled: popup.open && Audio.source !== null && !Audio.source.name.startsWith("bluez")
                 && !(Audio.source.audio?.muted ?? true)
    }

    Rectangle {
        implicitWidth: 380
        implicitHeight: body.implicitHeight + 28
        radius: 12
        color: Theme.surface
        border.color: Theme.track
        border.width: 1

        ColumnLayout {
            id: body
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            // Output.
            Text {
                text: "Output"
                color: Theme.accent
                font.family: Theme.font
                font.pixelSize: Theme.barFontSize + 1
                font.bold: true
            }
            VolumeSlider {
                Layout.fillWidth: true
                node: Audio.sink
            }
            AudioDeviceList {
                Layout.fillWidth: true
                devices: Audio.sinks
                current: Audio.sink
            }

            // Apps playing sound.
            Text {
                visible: Audio.playing.length > 0
                Layout.topMargin: 4
                text: "Apps"
                color: Theme.accent
                font.family: Theme.font
                font.pixelSize: Theme.barFontSize + 1
                font.bold: true
            }
            Repeater {
                model: ScriptModel {
                    values: Audio.playing
                }

                ColumnLayout {
                    id: app
                    required property var modelData
                    readonly property string media: modelData.properties["media.name"] ?? ""

                    Layout.fillWidth: true
                    spacing: 0

                    Text {
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        text: [Audio.appName(app.modelData), app.media].filter(s => s).join("  ·  ")
                        color: Theme.textDim
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSize - 2
                    }
                    VolumeSlider {
                        Layout.fillWidth: true
                        node: app.modelData
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.topMargin: 4
                implicitHeight: 1
                color: Theme.track
            }

            // Input.
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Text {
                    text: "Input"
                    color: Theme.accent
                    font.family: Theme.font
                    font.pixelSize: Theme.barFontSize + 1
                    font.bold: true
                }
                Text {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignRight
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    text: popup.recorders ? `In use by ${popup.recorders}` : "Not in use"
                    color: popup.recorders ? Theme.warning : Theme.textDim
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize - 2
                }
            }
            VolumeSlider {
                Layout.fillWidth: true
                node: Audio.source
                peak: micPeak.enabled ? micPeak.peak : -1
            }
            AudioDeviceList {
                Layout.fillWidth: true
                devices: Audio.sources
                current: Audio.source
            }

            RowLayout {
                Layout.fillWidth: true

                Item {
                    Layout.fillWidth: true
                }
                PillButton {
                    glyph: 0xf0493
                    label: "Sound settings"
                    onClicked: Quickshell.execDetached(["pavucontrol"])
                }
            }
        }
    }
}
