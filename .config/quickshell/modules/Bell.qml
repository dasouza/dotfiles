import QtQuick
import qs
import qs.services

// Notification count. Hovering opens the notification centre; right-click = do-not-disturb,
// middle-click = clear all.
BarItem {
    id: bell
    readonly property int count: Notifs.history.length

    glyph: Notifs.paused ? 0xf009b : count > 0 ? 0xf117b : 0xf009a
    label: count > 0 ? String(count) : ""
    color: Notifs.centerOpen || (count > 0 && !Notifs.paused) ? Theme.accent : Notifs.paused ? Theme.textDim : Theme.text

    BarPill {
        active: Notifs.centerOpen
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.MiddleButton | Qt.RightButton
        onClicked: event => {
            if (event.button === Qt.RightButton)
                Notifs.dnd = !Notifs.dnd;
            else
                Notifs.clearAll();
        }
    }

    HoverHandler {
        id: hover
    }

    NotifCenter {
        owner: bell
        ownerHovered: hover.hovered
    }
}
