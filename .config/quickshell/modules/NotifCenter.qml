import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs
import qs.services

// Notification centre: a panel at the top right, under the bell, with history grouped by app
// (newest group first, three per group until expanded), do-not-disturb and clear-all. Opens while
// the bell is hovered, or with Super+Shift+N until Escape or a click outside. Opening it clears the
// popups.
EdgePanel {
    id: panel

    pinned: Notifs.centerPinned
    onDismissed: Notifs.centerPinned = false
    onOpenChanged: Notifs.centerOpen = open
    // A card being swiped can take the pointer out of the panel.
    property var dragged: null
    busy: dragged !== null
    WlrLayershell.namespace: "quickshell-notification-centre"

    readonly property var groups: {
        const byApp = new Map();
        for (const e of Notifs.history) {
            const app = e.appName || "Other";
            if (!byApp.has(app))
                byApp.set(app, []);
            byApp.get(app).push(e);
        }
        return [...byApp].map(([app, entries]) => ({ app, entries }));
    }
    property var expandedApps: ({})

    PanelHeader {
        glyph: Notifs.paused ? 0xf009b : 0xf009a
        badgeColor: Theme.rose
        caption: "Notifications"
        title: Notifs.dnd ? "Do not disturb is on"
             : Notifs.onGameWorkspace ? "Paused on the game workspace" : "Popups are on"
    }

    Headline {
        lead: Notifs.paused ? "Quiet" : Notifs.history.length > 0 ? "Inbox" : "All clear"
        value: Notifs.paused ? "on" : Notifs.history.length > 0 ? String(Notifs.history.length) : ""
        note: Notifs.history.length > 0 ? "Drag sideways to dismiss" : "Nothing to catch up on"
        side: Notifs.paused && Notifs.history.length > 0 ? `${Notifs.history.length} saved` : ""
    }

    Flickable {
        visible: Notifs.history.length > 0
        Layout.fillWidth: true
        implicitHeight: Math.min(groupList.implicitHeight, 600)
        contentHeight: groupList.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: groupList
            width: parent.width
            spacing: 14

            Repeater {
                model: panel.groups

                ColumnLayout {
                    id: group
                    required property var modelData
                    readonly property bool open: panel.expandedApps[modelData.app] ?? false
                    readonly property int hidden: modelData.entries.length - 3

                    Layout.fillWidth: true
                    spacing: 6

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        CapsLabel {
                            text: group.modelData.app
                            color: Theme.text
                        }
                        Chip {
                            visible: group.modelData.entries.length > 1
                            label: group.modelData.entries.length
                        }
                        CapsLabel {
                            text: Notifs.age(group.modelData.entries[0].time)
                        }
                        Item {
                            Layout.fillWidth: true
                        }
                        PillButton {
                            visible: group.hidden > 0
                            label: group.open ? "Show less" : `Show ${group.hidden} more`
                            onClicked: {
                                const apps = Object.assign({}, panel.expandedApps);
                                apps[group.modelData.app] = !group.open;
                                panel.expandedApps = apps;
                            }
                        }
                        PillButton {
                            glyph: 0xf0156
                            onClicked: {
                                for (const e of group.modelData.entries)
                                    Notifs.remove(e);
                            }
                        }
                    }

                    Repeater {
                        model: group.open ? group.modelData.entries : group.modelData.entries.slice(0, 3)

                        NotifCard {
                            id: entryCard
                            required property var modelData
                            entry: modelData
                            inCenter: true
                            Layout.fillWidth: true
                            onSwipedAway: Notifs.remove(entry)
                            onDraggingChanged: panel.dragged = dragging ? entryCard : null
                            Component.onDestruction: if (panel.dragged === entryCard) panel.dragged = null
                        }
                    }
                }
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Item {
            Layout.fillWidth: true
        }
        PillButton {
            visible: Notifs.history.length > 0
            glyph: 0xf0e2c
            label: "Clear all"
            onClicked: Notifs.clearAll()
        }
        PillButton {
            glyph: Notifs.dnd ? 0xf009a : 0xf009b
            label: Notifs.dnd ? "Turn popups on" : "Do not disturb"
            active: Notifs.dnd
            onClicked: Notifs.dnd = !Notifs.dnd
        }
    }
}
