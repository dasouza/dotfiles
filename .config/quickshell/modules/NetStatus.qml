import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking
import Quickshell.Bluetooth
import qs

// Ethernet, Wi-Fi and Bluetooth state; hovering one opens its panel.
// Clicking Ethernet opens nm-connection-editor and Bluetooth blueman-manager; right-clicking
// Bluetooth toggles it.
RowLayout {
    id: root
    spacing: Theme.barSpacing

    readonly property var wired: Networking.devices.values.find(d => d.type === DeviceType.Wired) ?? null
    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var wifiNetwork: wifi?.networks.values.find(n => n.connected) ?? null
    readonly property var bluetooth: Bluetooth.defaultAdapter

    component Icon: Text {
        id: icon
        property var action: null
        property bool active: false // its panel is open
        font.family: Theme.font
        font.pixelSize: Theme.barIconSize

        BarPill {
            active: icon.active
        }
        MouseArea {
            anchors.fill: parent
            enabled: icon.action !== null
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: event => parent.action?.(event.button)
        }
    }

    // Ethernet: connected, connecting (dim), or cable in but off (red). Hidden without a cable.
    // Hovering shows the connection, link speed, live traffic and addresses (EthernetCard).
    Icon {
        id: ethernet
        active: ethPopup.open
        visible: root.wired?.hasLink ?? false
        text: String.fromCodePoint(root.wired?.connected ? 0xef09 : 0xf1616)
        color: ethPopup.open ? Theme.accent : root.wired?.connected ? Theme.text
             : root.wired?.state === ConnectionState.Connecting ? Theme.textDim : Theme.urgent
        action: () => Quickshell.execDetached(["nm-connection-editor"])

        HoverHandler {
            id: ethHover
        }

        EthernetCard {
            id: ethPopup
            owner: ethernet
            ownerHovered: ethHover.hovered
            device: root.wired
        }
    }

    // Wi-Fi: off, disconnected, or five signal levels.
    // Hovering shows the connection and the nearby networks to choose from (WifiPanel).
    Icon {
        id: wifiIcon
        active: wifiPanel.open
        visible: root.wifi !== null
        text: String.fromCodePoint(!Networking.wifiEnabled ? 0xf092e
            : !root.wifiNetwork ? 0xf0923
            : [0xf092f, 0xf091f, 0xf0922, 0xf0925, 0xf0928][Math.min(4, Math.floor(root.wifiNetwork.signalStrength * 5))])
        color: wifiPanel.open ? Theme.accent : !Networking.wifiEnabled ? Theme.urgent : root.wifiNetwork ? Theme.text : Theme.textDim

        HoverHandler {
            id: wifiHover
        }

        WifiPanel {
            id: wifiPanel
            owner: wifiIcon
            ownerHovered: wifiHover.hovered
            device: root.wifi
            network: root.wifiNetwork
        }
    }

    // Bluetooth: off, on, or with a device connected.
    // Hovering shows the paired devices with their battery (BluetoothCard).
    Icon {
        id: btIcon
        active: btPopup.open
        visible: root.bluetooth !== null
        readonly property bool connected: root.bluetooth?.devices.values.some(d => d.connected) ?? false
        text: String.fromCodePoint(!root.bluetooth?.enabled ? 0xf00b2 : connected ? 0xf00b1 : 0xf00af)
        color: btPopup.open ? Theme.accent : !root.bluetooth?.enabled ? Theme.urgent : connected ? Theme.accent : Theme.text
        action: button => {
            if (button === Qt.RightButton)
                root.bluetooth.enabled = !root.bluetooth.enabled;
            else
                Quickshell.execDetached(["blueman-manager"]);
        }

        HoverHandler {
            id: btHover
        }

        BluetoothCard {
            id: btPopup
            owner: btIcon
            ownerHovered: btHover.hovered
            adapter: root.bluetooth
        }
    }
}
