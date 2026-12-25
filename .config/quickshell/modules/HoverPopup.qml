import QtQuick
import Quickshell
import qs

// Panel that slides out of the bar, joined to it by curved corners, while `owner` (or the card itself) is hovered.
// The owner feeds its hover state into `ownerHovered`; the content goes inside as children.
PopupWindow {
    id: popup

    required property Item owner
    property bool ownerHovered: false
    // Keeps an open panel open without the pointer, e.g. while a menu opened from it is showing.
    property bool busy: false
    // Which side of the owner the card lines up with: Edges.Left, Edges.Right, or 0 for centred.
    property int edge: 0
    property bool open: false
    default property alias content: holder.data

    // Emitted just before the card shows, to reset its state (month, etc.).
    signal opening

    // Short delays so the card doesn't flash when the pointer just passes by, and stays open
    // if the pointer slips off it for a moment.
    readonly property bool hovered: ownerHovered || cardHover.hovered || (open && busy)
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
            popup.opening();
            popup.ownerY = popup.owner.mapToItem(null, 0, 0).y;
            popup.open = true;
        }
    }
    Timer {
        id: closeTimer
        interval: 300
        onTriggered: popup.open = false
    }

    // Where the owner sits inside the bar, so the panel starts exactly at the bar's lower edge.
    property real ownerY: 0
    // 0 = tucked behind the bar, 1 = fully out.
    property real reveal: open ? 1 : 0
    Behavior on reveal {
        NumberAnimation {
            duration: popup.open ? 260 : 160
            easing.type: popup.open ? Easing.OutCubic : Easing.InCubic
        }
    }

    visible: open || reveal > 0
    color: "transparent"
    implicitWidth: card.implicitWidth
    implicitHeight: card.implicitHeight

    anchor.item: owner
    anchor.rect.width: owner.width
    anchor.rect.height: Theme.barHeight - ownerY
    anchor.edges: Edges.Bottom | edge
    anchor.gravity: Edges.Bottom | (edge === Edges.Right ? Edges.Left : edge === Edges.Left ? Edges.Right : 0)

    PanelFrame {
        id: card
        y: -height * (1 - popup.reveal)
        width: parent.width
        height: parent.height
        implicitWidth: holder.implicitWidth + 2 * inset
        implicitHeight: holder.implicitHeight + 2 * padding

        HoverHandler {
            id: cardHover
        }

        Item {
            id: holder
            x: card.inset
            y: card.padding
            implicitWidth: children.length > 0 ? children[0].implicitWidth : 0
            implicitHeight: children.length > 0 ? children[0].implicitHeight : 0
        }
    }
}
