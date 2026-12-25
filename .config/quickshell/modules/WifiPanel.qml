import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Wayland
import qs

// Panel for the Wi-Fi icon. While connected: network and signal, live traffic, band / channel /
// link speed and addresses. Below, the nearby networks (connected first, then by signal), scanned
// while it's open: click one to connect, or to type its password if it's secured and not saved yet.
// The selected row also offers disconnect/forget.
EdgePanel {
    id: panel

    required property var device
    property var network: null
    readonly property string iface: device?.name ?? ""
    readonly property bool connected: Networking.wifiEnabled && network !== null
    readonly property int signal: Math.round((network?.signalStrength ?? 0) * 100)
    readonly property color signalColor: signal < 25 ? Theme.urgent : signal < 45 ? Theme.warning : Theme.accent

    // From scripts/net-info.sh; refreshed while the card is open.
    property var info: ({})
    onOpening: infoQuery.running = true

    readonly property int freq: Number(info.freq ?? 0)
    readonly property string band: freq >= 5925 ? "6 GHz" : freq >= 4900 ? "5 GHz" : freq > 0 ? "2.4 GHz" : "—"
    // Wi-Fi 6 on 6 GHz is sold as 6E.
    readonly property string generation: !info.gen ? "" : info.gen === "6" && freq >= 5925 ? "Wi-Fi 6E" : `Wi-Fi ${info.gen}`

    Process {
        id: infoQuery
        command: ["sh", Quickshell.shellPath("scripts/net-info.sh"), panel.iface]
        stdout: StdioCollector {
            onStreamFinished: {
                const found = {};
                for (const line of text.trim().split("\n")) {
                    const i = line.indexOf("=");
                    if (i > 0)
                        found[line.slice(0, i)] = line.slice(i + 1);
                }
                panel.info = found;
            }
        }
    }

    // Signal and bitrate drift, so the details are re-read every few seconds while open.
    Timer {
        running: panel.open && panel.connected
        interval: 4000
        repeat: true
        onTriggered: infoQuery.running = true
    }

    // Network that accepted us but hasn't handed out an IP address yet. NetworkManager gives up after
    // 45 s and starts over, so this is kept through the short pauses between its attempts.
    property string waitingFor: ""
    property int idleChecks: 0
    readonly property var connecting: networks.find(n => n.state === ConnectionState.Connecting) ?? null
    onConnectedChanged: if (connected) waitingFor = ""

    Timer {
        running: panel.open && (panel.connecting !== null || panel.waitingFor !== "")
        interval: 1000
        repeat: true
        triggeredOnStart: true
        onTriggered: stateQuery.running = true
    }
    // "70 (connecting (getting IP configuration))"; below 40 the device isn't trying to connect.
    Process {
        id: stateQuery
        command: ["nmcli", "-g", "GENERAL.STATE", "device", "show", panel.iface]
        stdout: StdioCollector {
            onStreamFinished: {
                const state = parseInt(text) || 0;
                panel.idleChecks = state < 40 ? panel.idleChecks + 1 : 0;
                if (state === 70 && panel.connecting)
                    panel.waitingFor = panel.connecting.name;
                else if (state === 100 || panel.idleChecks > 8)
                    panel.waitingFor = "";
            }
        }
    }
    // Asks for a scan right away; the list updates by itself as results come in. NetworkManager
    // refuses scans that follow each other too closely, hence the pause before the next one.
    Process {
        id: rescan
        command: ["nmcli", "device", "wifi", "rescan", "ifname", panel.iface]
    }
    Timer {
        id: rescanShown
        interval: 5000
    }

    // Unlike disconnecting the network, this also keeps NetworkManager from trying again by itself.
    function stopConnecting() {
        waitingFor = "";
        selected = "";
        Quickshell.execDetached(["nmcli", "device", "disconnect", iface]);
    }

    // Name of the expanded row, the password typed for it and the last failure.
    property string selected: ""
    property string psk: ""
    property string failure: ""

    onOpenChanged: {
        selected = "";
        psk = "";
        failure = "";
        askPsk = "";
        waitingFor = "";
        idleChecks = 0;
    }

    // Scan only while the panel is showing.
    Binding {
        target: panel.device
        property: "scannerEnabled"
        value: panel.open
        when: panel.device !== null
    }

    readonly property var networks: (device?.networks.values ?? [])
        .filter(n => n.name !== "")
        .sort((a, b) => (b.connected - a.connected) || (b.signalStrength - a.signalStrength))

    function signalGlyph(strength) {
        return [0xf092f, 0xf091f, 0xf0922, 0xf0925, 0xf0928][Math.min(4, Math.floor(strength * 5))];
    }
    function secured(network) {
        return network.security !== WifiSecurityType.Open && network.security !== WifiSecurityType.Owe;
    }
    // Saved and open networks connect straight away; the row stays expanded for disconnect/forget.
    function choose(network) {
        failure = "";
        psk = "";
        if (selected === network.name) {
            selected = "";
            return;
        }
        selected = network.name;
        const trying = network.state === ConnectionState.Connecting || waitingFor === network.name;
        if (!network.connected && !trying && (network.known || !secured(network)))
            network.connect();
    }
    function needsPsk(network) {
        return !network.connected && secured(network) && (!network.known || askPsk === network.name);
    }
    // Set when a saved network's password was rejected, so its row asks for a new one.
    property string askPsk: ""

    // Holds the panel open and gives it the keyboard while a password is being asked for.
    typing: {
        const network = networks.find(n => n.name === selected);
        return Networking.wifiEnabled && network !== undefined && needsPsk(network);
    }
    onDismissed: selected = ""
    WlrLayershell.namespace: "quickshell-wifi"

    PanelHeader {
        glyph: !Networking.wifiEnabled ? 0xf092e
             : !panel.connected ? 0xf0923 : panel.signalGlyph(panel.network.signalStrength)
        badgeColor: Theme.sage
        caption: "Network"
        title: panel.connected ? ["Connected", panel.generation || "Wi-Fi"].join("  ·  ") : "Wi-Fi"

        PillButton {
            glyph: Networking.wifiEnabled ? 0xf092e : 0xf0928
            label: Networking.wifiEnabled ? "Turn off" : "Turn on"
            active: !Networking.wifiEnabled
            onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
        }
    }

    Headline {
        lead: panel.connected ? panel.network.name : "Wi-Fi"
        value: !Networking.wifiEnabled ? "Off" : panel.connected ? `${panel.signal}%` : "On"
        valueColor: !Networking.wifiEnabled ? Theme.urgent : panel.connected ? panel.signalColor : Theme.accent
        note: !Networking.wifiEnabled ? "Turn it on to see nearby networks"
            : panel.connected ? (panel.info.security || "Open network")
            : panel.networks.length === 0 ? "Searching for networks…" : "Not connected"
        side: panel.connected && panel.info.dbm !== undefined ? `${panel.info.dbm} dBm` : ""
    }

    TrafficGraph {
        visible: panel.connected
        iface: panel.iface
        active: panel.open && panel.connected
    }

    // Band, channel and link speed.
    RowLayout {
        visible: panel.connected
        Layout.fillWidth: true
        spacing: 8

        StatTile {
            label: "Band"
            value: panel.band
        }
        // Wider than the others: "149 · 160 MHz" is the longest value.
        StatTile {
            Layout.preferredWidth: 1.6
            label: "Channel"
            value: !panel.info.chan ? "—" : panel.info.width ? `${panel.info.chan} · ${panel.info.width} MHz` : panel.info.chan
        }
        StatTile {
            label: "Link"
            value: panel.info.rx ? `${Math.round(Number(panel.info.rx))} Mb/s` : "—"
        }
    }

    InfoRows {
        visible: panel.connected && shown.length > 0
        rows: [
            ["IP", panel.info.ip],
            ["Gateway", panel.info.gateway],
            ["DNS", panel.info.dns],
            ["MAC", panel.info.mac],
            ["Interface", panel.iface]
        ]
    }

    RowLayout {
        visible: Networking.wifiEnabled
        Layout.fillWidth: true

        CapsLabel {
            Layout.fillWidth: true
            text: `Networks  ·  ${panel.networks.length}`
        }
        PillButton {
            glyph: 0xf0450
            label: rescanShown.running ? "Searching…" : "Refresh"
            enabled: !rescanShown.running
            opacity: enabled ? 1 : 0.6
            onClicked: {
                rescanShown.start();
                rescan.running = true;
            }
        }
    }
    SansText {
        visible: panel.waitingFor !== ""
        Layout.fillWidth: true
        text: `${panel.waitingFor} accepted the connection, but hasn't given this computer an address yet.`
        color: Theme.warning
        wrapMode: Text.Wrap
    }
    SansText {
        visible: panel.failure !== ""
        Layout.fillWidth: true
        text: panel.failure
        color: Theme.urgent
        wrapMode: Text.Wrap
    }

    Flickable {
        id: networkList
        visible: Networking.wifiEnabled && panel.networks.length > 0
        Layout.fillWidth: true
        implicitHeight: Math.min(list.implicitHeight, 480, Math.max(130, panel.screen.height - (panel.connected ? 640 : 300)))
        contentHeight: list.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: list
            width: parent.width
            spacing: 8

            Repeater {
                // ScriptModel keeps delegates for the same networks while the order changes.
                model: ScriptModel {
                    values: panel.networks
                }

                Rectangle {
                    id: row
                    required property var modelData
                    readonly property bool expanded: panel.selected === modelData.name
                    readonly property bool busy: modelData.stateChanging
                        || modelData.state === ConnectionState.Connecting
                    readonly property bool waiting: panel.waitingFor === modelData.name && !modelData.connected
                    readonly property bool trying: waiting || modelData.state === ConnectionState.Connecting

                    Layout.fillWidth: true
                    implicitHeight: rowContent.implicitHeight + 16
                    radius: 18
                    color: expanded || rowHover.hovered ? Theme.surfaceHigh : Theme.surface

                    Connections {
                        target: row.modelData
                        function onConnectionFailed(reason) {
                            panel.failure = `Couldn't connect to ${row.modelData.name}: ${ConnectionFailReason.toString(reason)}`;
                            // Wrong or missing password: ask for it again.
                            if (reason === ConnectionFailReason.NoSecrets && panel.secured(row.modelData)) {
                                panel.selected = row.modelData.name;
                                panel.askPsk = row.modelData.name;
                                panel.psk = "";
                            }
                        }
                    }

                    HoverHandler {
                        id: rowHover
                        cursorShape: Qt.PointingHandCursor
                    }

                    ColumnLayout {
                        id: rowContent
                        anchors.fill: parent
                        anchors.margins: 8
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            TapHandler {
                                onTapped: panel.choose(row.modelData)
                            }

                            IconBadge {
                                glyph: panel.signalGlyph(row.modelData.signalStrength)
                                size: 34
                                lobes: row.modelData.connected ? 8 : 0
                                color: row.modelData.connected ? Theme.accent : Theme.track
                                ink: row.modelData.connected ? Theme.badgeInk : Theme.text
                            }
                            SansText {
                                Layout.fillWidth: true
                                text: row.modelData.name
                            }
                            CapsLabel {
                                text: row.waiting ? "Waiting for address" : row.busy ? (row.modelData.connected ? "Disconnecting…" : "Connecting…")
                                    : row.modelData.connected ? "Connected"
                                    : row.modelData.known ? "Saved" : ""
                                visible: text !== ""
                                color: row.waiting ? Theme.warning : row.modelData.connected ? Theme.accent : Theme.textDim
                            }
                            Text {
                                visible: panel.secured(row.modelData)
                                text: String.fromCodePoint(0xf033e)
                                color: Theme.textDim
                                font.family: Theme.font
                                font.pixelSize: Theme.fontSize
                            }
                        }

                        // Password for a secured network that isn't saved yet (or was rejected).
                        RowLayout {
                            visible: row.expanded && panel.needsPsk(row.modelData)
                            Layout.fillWidth: true
                            spacing: 8

                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: 30
                                radius: 15
                                color: Theme.background
                                border.color: pskInput.activeFocus ? Theme.accent : Theme.track
                                border.width: 1

                                TextInput {
                                    id: pskInput
                                    anchors.fill: parent
                                    anchors.leftMargin: 12
                                    anchors.rightMargin: 12
                                    verticalAlignment: TextInput.AlignVCenter
                                    text: panel.psk
                                    onTextEdited: panel.psk = text
                                    echoMode: TextInput.Password
                                    color: Theme.text
                                    selectionColor: Theme.accent
                                    selectedTextColor: Theme.accentText
                                    font.family: Theme.font
                                    font.pixelSize: Theme.fontSize
                                    clip: true
                                    onAccepted: connectButton.clicked()

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        visible: pskInput.text === ""
                                        text: "Password"
                                        color: Theme.textDim
                                        font: pskInput.font
                                    }
                                }
                            }
                            PillButton {
                                id: connectButton
                                label: "Connect"
                                onClicked: {
                                    if (panel.psk === "")
                                        return;
                                    panel.failure = "";
                                    panel.askPsk = "";
                                    row.modelData.connectWithPsk(panel.psk);
                                    panel.psk = "";
                                }
                            }
                        }

                        // Stop while connecting; other actions for the connected or a saved network.
                        RowLayout {
                            visible: row.trying || (row.expanded && (row.modelData.connected || row.modelData.known))
                            Layout.fillWidth: true
                            spacing: 8

                            Item {
                                Layout.fillWidth: true
                            }
                            PillButton {
                                visible: row.trying
                                glyph: 0xf0156
                                label: "Stop"
                                fill: Theme.track
                                onClicked: panel.stopConnecting()
                            }
                            PillButton {
                                visible: row.expanded && row.modelData.connected
                                glyph: 0xf0319
                                label: "Disconnect"
                                onClicked: {
                                    row.modelData.disconnect();
                                    panel.selected = "";
                                }
                            }
                            PillButton {
                                visible: row.expanded && row.modelData.known
                                glyph: 0xf0a7a
                                label: "Forget"
                                onClicked: {
                                    row.modelData.forget();
                                    panel.selected = "";
                                }
                            }
                        }
                    }

                    onExpandedChanged: {
                        if (expanded && panel.needsPsk(modelData))
                            pskInput.forceActiveFocus();
                    }
                }
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true

        Item {
            Layout.fillWidth: true
        }
        PillButton {
            glyph: 0xf0493
            label: "Network settings"
            onClicked: {
                panel.dismiss();
                Quickshell.execDetached(["nm-connection-editor"]);
            }
        }
    }
}
