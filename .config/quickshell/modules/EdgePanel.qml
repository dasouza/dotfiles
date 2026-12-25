import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs

// Panel at the top right that stays open until dismissed, for the notification centre and the
// Wi-Fi picker. Looks like HoverPopup, but it's a layer-shell panel because Hyprland's focus grab
// treated every click inside a popup as outside, closing it before buttons got the click.
// Children are stacked in a column. Clicking outside or Escape emits `dismissed`.
PanelWindow {
    id: window

    required property Item owner
    property bool open: false
    property int contentWidth: 420
    default property alias content: column.data
    signal dismissed

    // 0 = tucked behind the bar, 1 = fully out.
    property real reveal: open ? 1 : 0
    Behavior on reveal {
        NumberAnimation {
            duration: window.open ? 260 : 160
            easing.type: window.open ? Easing.OutCubic : Easing.InCubic
        }
    }

    visible: open || reveal > 0
    anchors {
        top: true
        right: true
    }
    exclusiveZone: 0
    color: "transparent"
    implicitWidth: contentWidth + 2 * card.inset
    implicitHeight: Math.max(1, column.implicitHeight + 2 * card.padding)
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    // The bar is included so clicking the icon closes the panel instead of reopening it.
    HyprlandFocusGrab {
        active: window.open
        windows: [window, window.owner.QsWindow.window]
        onCleared: window.dismissed()
    }

    PanelFrame {
        id: card
        y: -height * (1 - window.reveal)
        width: parent.width
        height: parent.height
        focus: true
        Keys.onEscapePressed: window.dismissed()

        ColumnLayout {
            id: column
            x: card.inset
            y: card.padding
            width: window.contentWidth
            spacing: 12
        }
    }
}
