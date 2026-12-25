import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import qs

// Panel for the Bluetooth icon: state and an on/off button, then the paired devices (connected
// first) with their battery where they report one. Clicking a device connects or disconnects it.
HoverPopup {
    id: popup

    property var adapter: null
    readonly property bool btOn: adapter?.enabled ?? false
    readonly property var devices: (adapter?.devices.values ?? [])
        .filter(d => d.paired || d.connected)
        .sort((a, b) => (b.connected - a.connected) || a.name.localeCompare(b.name))
    readonly property int connectedCount: devices.filter(d => d.connected).length

    edge: Edges.Right

    // Freedesktop icon name from BlueZ → Nerd Font glyph.
    function deviceGlyph(icon) {
        return icon.includes("headset") ? 0xf02ce
             : icon.includes("headphone") || icon === "audio-card" ? 0xf02cb
             : icon.includes("speaker") ? 0xf04c3
             : icon.includes("mouse") ? 0xf037d
             : icon.includes("keyboard") ? 0xf030c
             : icon.includes("gaming") ? 0xf0297
             : icon.includes("phone") ? 0xf011c
             : icon.includes("computer") ? 0xf0322
             : 0xf00af;
    }
    function levelColor(battery) {
        return battery <= 0.15 ? Theme.urgent : battery <= 0.3 ? Theme.warning : Theme.good;
    }

    Item {
        implicitWidth: 400
        implicitHeight: body.implicitHeight

        ColumnLayout {
            id: body
            width: parent.width
            spacing: 12

            PanelHeader {
                glyph: !popup.btOn ? 0xf00b2 : popup.connectedCount > 0 ? 0xf00b1 : 0xf00af
                badgeColor: Theme.sky
                caption: "Bluetooth"
                title: popup.adapter?.name ?? ""

                PillButton {
                    glyph: popup.btOn ? 0xf00b2 : 0xf00af
                    label: popup.btOn ? "Turn off" : "Turn on"
                    active: !popup.btOn
                    onClicked: popup.adapter.enabled = !popup.adapter.enabled
                }
            }

            Headline {
                lead: popup.connectedCount > 0 ? "Connected" : "Bluetooth"
                value: !popup.btOn ? "Off" : popup.connectedCount > 0 ? String(popup.connectedCount) : "On"
                valueColor: popup.btOn ? Theme.accent : Theme.urgent
                note: !popup.btOn ? "Turn it on to connect your devices"
                    : popup.devices.length === 0 ? "No paired devices"
                    : popup.adapter?.discovering ? "Searching…"
                    : popup.connectedCount > 0 ? popup.devices.filter(d => d.connected).map(d => d.name).join(", ")
                    : "Nothing connected"
            }

            // Paired devices.
            CapsLabel {
                visible: deviceList.visible
                text: "Devices"
            }
            ColumnLayout {
                id: deviceList
                visible: popup.btOn && popup.devices.length > 0
                Layout.fillWidth: true
                spacing: 8

                Repeater {
                    model: ScriptModel {
                        values: popup.devices
                    }

                    Rectangle {
                        id: row
                        required property var modelData
                        readonly property bool busy: modelData.state === BluetoothDeviceState.Connecting
                                                     || modelData.state === BluetoothDeviceState.Disconnecting

                        Layout.fillWidth: true
                        implicitHeight: rowContent.implicitHeight + 20
                        radius: 18
                        color: rowHover.hovered ? Theme.surfaceHigh : Theme.surface

                        HoverHandler {
                            id: rowHover
                            cursorShape: Qt.PointingHandCursor
                        }
                        TapHandler {
                            onTapped: {
                                if (row.busy)
                                    return;
                                if (row.modelData.connected)
                                    row.modelData.disconnect();
                                else
                                    row.modelData.connect();
                            }
                        }

                        RowLayout {
                            id: rowContent
                            anchors.fill: parent
                            anchors.margins: 10
                            anchors.rightMargin: 14
                            spacing: 12

                            IconBadge {
                                glyph: popup.deviceGlyph(row.modelData.icon ?? "")
                                size: 38
                                lobes: row.modelData.connected ? 8 : 0
                                color: row.modelData.connected ? Theme.accent : Theme.track
                                ink: row.modelData.connected ? Theme.badgeInk : Theme.text
                            }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1

                                SansText {
                                    Layout.fillWidth: true
                                    text: row.modelData.name
                                }
                                CapsLabel {
                                    text: row.modelData.state === BluetoothDeviceState.Connecting ? "Connecting…"
                                        : row.modelData.state === BluetoothDeviceState.Disconnecting ? "Disconnecting…"
                                        : row.modelData.connected ? "Connected" : "Paired"
                                    color: row.modelData.connected ? Theme.accent : Theme.textDim
                                }
                            }
                            WavyBar {
                                visible: batteryText.visible
                                Layout.preferredWidth: 60
                                value: row.modelData.battery
                                color: popup.levelColor(row.modelData.battery)
                            }
                            SansText {
                                id: batteryText
                                visible: row.modelData.connected && row.modelData.batteryAvailable
                                text: `${Math.round(row.modelData.battery * 100)}%`
                                color: popup.levelColor(row.modelData.battery)
                            }
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true

                CapsLabel {
                    Layout.fillWidth: true
                    text: "Click a device to connect or disconnect"
                    font.capitalization: Font.MixedCase
                }
                PillButton {
                    glyph: 0xf0493
                    label: "Settings"
                    onClicked: Quickshell.execDetached(["blueman-manager"])
                }
            }
        }
    }
}
