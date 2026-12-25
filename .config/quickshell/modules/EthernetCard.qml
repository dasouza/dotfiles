import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import qs

// Panel for the Ethernet icon: connection name and link speed, live traffic, duplex / MTU /
// interface, and the addresses.
HoverPopup {
    id: popup

    property var device: null
    readonly property string iface: device?.name ?? ""
    readonly property bool connected: device?.connected ?? false
    readonly property bool connecting: device?.state === ConnectionState.Connecting

    // From scripts/net-info.sh; refreshed when the card opens.
    property var info: ({})
    property int mtu: 0
    readonly property int speed: Number(info.speed ?? -1)
    readonly property string speedText: speed >= 1000 ? `${+(speed / 1000).toFixed(1)} Gb/s` : speed > 0 ? `${speed} Mb/s` : "—"

    edge: Edges.Right
    onOpening: {
        infoQuery.running = true;
        mtuFile.reload();
    }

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
    FileView {
        id: mtuFile
        path: popup.iface ? `/sys/class/net/${popup.iface}/mtu` : ""
        onLoaded: popup.mtu = Number(text().trim()) || 0
    }

    Item {
        implicitWidth: 420
        implicitHeight: body.implicitHeight

        ColumnLayout {
            id: body
            width: parent.width
            spacing: 12

            PanelHeader {
                glyph: popup.connected ? 0xef09 : 0xf1616
                badgeColor: Theme.sage
                caption: "Network"
                title: popup.connected ? "Connected  ·  Ethernet" : "Ethernet"
            }

            Headline {
                lead: popup.info.conn || "Ethernet"
                value: popup.connecting ? "Waiting" : !popup.connected ? "Off" : popup.speed > 0 ? popup.speedText : ""
                valueColor: popup.connected ? Theme.accent : popup.connecting ? Theme.warning : Theme.urgent
                note: popup.connected ? "Click the icon for network settings" : popup.connecting ? "Cable plugged in, no connection yet" : "Cable plugged in, but not connected"
            }

            TrafficGraph {
                visible: popup.connected
                iface: popup.iface
                active: popup.open && popup.connected
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                StatTile {
                    label: "Duplex"
                    value: popup.info.duplex === "full" ? "Full" : popup.info.duplex === "half" ? "Half" : "—"
                }
                StatTile {
                    label: "MTU"
                    value: popup.mtu > 0 ? `${popup.mtu}` : "—"
                }
                StatTile {
                    label: "Interface"
                    value: popup.iface || "—"
                }
            }

            InfoRows {
                rows: [
                    ["IP", popup.info.ip],
                    ["Gateway", popup.info.gateway],
                    ["DNS", popup.info.dns],
                    ["MAC", popup.info.mac]
                ]
            }
        }
    }
}
