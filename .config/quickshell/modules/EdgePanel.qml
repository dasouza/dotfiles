import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs

// Like HoverPopup, but as a layer-shell panel, for the notification centre and the Wi-Fi panel:
// those need the keyboard (Escape, typing a password), which a popup of the bar can't get.
// Opens while `owner` (or the panel) is hovered, and stays while `busy`, `typing` or `pinned`.
// `pinned` (opened from the keyboard) and `typing` take the keyboard; clicking outside or Escape
// then closes the panel and emits `dismissed`. Children are stacked in a column.
PanelWindow {
    id: window

    required property Item owner
    property bool ownerHovered: false
    property bool pinned: false
    property bool typing: false
    property bool busy: false
    property bool hoverOpen: false
    readonly property bool open: pinned || hoverOpen
    property int contentWidth: 420
    default property alias content: column.data
    signal opening
    signal dismissed

    function dismiss() {
        openTimer.stop();
        hoverOpen = false;
        dismissed();
    }

    // Lines the panel up with the owner's right edge, as HoverPopup does.
    property real rightMargin: 0
    function prepare() {
        const right = owner.mapToItem(null, owner.width, 0).x;
        rightMargin = Math.max(0, owner.QsWindow.window.width - right);
        opening();
    }
    onPinnedChanged: if (pinned && !hoverOpen) prepare()

    // Same delays as HoverPopup.
    readonly property bool hovered: ownerHovered || cardHover.hovered || (open && (busy || typing))
    onHoveredChanged: {
        if (hovered) {
            closeTimer.stop();
            openTimer.restart();
        } else {
            openTimer.stop();
            closeTimer.restart();
        }
    }
    Timer {
        id: openTimer
        interval: 200
        onTriggered: {
            if (!window.open)
                window.prepare();
            window.hoverOpen = true;
        }
    }
    Timer {
        id: closeTimer
        interval: 300
        onTriggered: window.hoverOpen = false
    }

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
    margins.right: rightMargin
    exclusiveZone: 0
    color: "transparent"
    implicitWidth: contentWidth + 2 * card.inset
    implicitHeight: Math.max(1, column.implicitHeight + 2 * card.padding)
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: pinned || typing ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    // Not while merely hovered: the grab would take the keyboard from the window in use.
    HyprlandFocusGrab {
        active: window.open && (window.pinned || window.typing)
        windows: [window, window.owner.QsWindow.window]
        onCleared: window.dismiss()
    }

    PanelFrame {
        id: card
        y: -height * (1 - window.reveal)
        width: parent.width
        height: parent.height
        focus: true
        Keys.onEscapePressed: window.dismiss()

        HoverHandler {
            id: cardHover
        }

        ColumnLayout {
            id: column
            x: card.inset
            y: card.padding
            width: window.contentWidth
            spacing: 12
        }
    }
}
