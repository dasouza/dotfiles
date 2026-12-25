import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import qs

// Panel for the Wi-Fi icon: network name and signal, live traffic with a small graph, band /
// channel / link speed, and the addresses. Off or disconnected, it only says so.
HoverPopup {
    id: popup

    property var device: null
    property var network: null
    readonly property string iface: device?.name ?? ""
    readonly property bool connected: Networking.wifiEnabled && network !== null
    readonly property int signal: Math.round((network?.signalStrength ?? 0) * 100)
    readonly property color signalColor: signal < 25 ? Theme.urgent : signal < 45 ? Theme.warning : Theme.accent

    // From scripts/net-info.sh; refreshed while the card is open.
    property var info: ({})

    edge: Edges.Right
    onOpening: infoQuery.running = true

    function signalGlyph(strength) {
        return [0xf092f, 0xf091f, 0xf0922, 0xf0925, 0xf0928][Math.min(4, Math.floor(strength * 5))];
    }
    readonly property int freq: Number(info.freq ?? 0)
    readonly property string band: freq >= 5925 ? "6 GHz" : freq >= 4900 ? "5 GHz" : freq > 0 ? "2.4 GHz" : "—"
    // Wi-Fi 6 on 6 GHz is sold as 6E.
    readonly property string generation: !info.gen ? "" : info.gen === "6" && freq >= 5925 ? "Wi-Fi 6E" : `Wi-Fi ${info.gen}`

    Process {
        id: infoQuery
        command: ["sh", Quickshell.shellPath("scripts/net-info.sh"), popup.iface]
        stdout: StdioCollector {
            onStreamFinished: {
                const found = {};
                for (const line of text.trim().split("\n")) {
                    const i = line.indexOf("=");
                    if (i > 0)
                        found[line.slice(0, i)] = line.slice(i + 1);
                }
                popup.info = found;
            }
        }
    }

    // Signal and bitrate drift, so the details are re-read every few seconds while open.
    Timer {
        running: popup.open && popup.connected
        interval: 4000
        repeat: true
        onTriggered: infoQuery.running = true
    }

    Item {
        implicitWidth: 420
        implicitHeight: body.implicitHeight

        ColumnLayout {
            id: body
            width: parent.width
            spacing: 12

            PanelHeader {
                glyph: !Networking.wifiEnabled ? 0xf092e
                     : !popup.connected ? 0xf0923 : popup.signalGlyph(popup.network.signalStrength)
                badgeColor: Theme.sage
                caption: "Network"
                title: popup.connected ? ["Connected", popup.generation || "Wi-Fi"].join("  ·  ") : "Wi-Fi"
            }

            Headline {
                lead: popup.connected ? popup.network.name : "Wi-Fi"
                value: !Networking.wifiEnabled ? "Off" : popup.connected ? `${popup.signal}%` : "No network"
                valueColor: !Networking.wifiEnabled ? Theme.urgent : popup.connected ? popup.signalColor : Theme.textDim
                note: popup.connected ? (popup.info.security || "Open network")
                    : Networking.wifiEnabled ? "Click the icon to choose a network" : "Click the icon to turn it on"
                side: popup.connected && popup.info.dbm !== undefined ? `${popup.info.dbm} dBm` : ""
            }

            TrafficGraph {
                visible: popup.connected
                iface: popup.iface
                active: popup.open && popup.connected
            }

            // Band, channel and link speed.
            RowLayout {
                visible: popup.connected
                Layout.fillWidth: true
                spacing: 8

                StatTile {
                    label: "Band"
                    value: popup.band
                }
                // Wider than the others: "149 · 160 MHz" is the longest value.
                StatTile {
                    Layout.preferredWidth: 1.6
                    label: "Channel"
                    value: !popup.info.chan ? "—" : popup.info.width ? `${popup.info.chan} · ${popup.info.width} MHz` : popup.info.chan
                }
                StatTile {
                    label: "Link"
                    value: popup.info.rx ? `${Math.round(Number(popup.info.rx))} Mb/s` : "—"
                }
            }

            InfoRows {
                visible: popup.connected && shown.length > 0
                rows: [
                    ["IP", popup.info.ip],
                    ["Gateway", popup.info.gateway],
                    ["DNS", popup.info.dns],
                    ["MAC", popup.info.mac],
                    ["Interface", popup.iface]
                ]
            }
        }
    }
}
