import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs

// Keeps the screen awake (hypridle won't dim/lock) while active. Hovering opens a panel to choose.
Text {
    id: root
    property bool active: false

    IdleInhibitor {
        enabled: root.active
        window: root.QsWindow.window
    }

    text: String.fromCodePoint(active ? 0xf06e8 : 0xf06e9)
    color: active || popup.open ? Theme.accent : Theme.text
    font.family: Theme.font
    font.pixelSize: Theme.barIconSize

    BarPill {
        active: popup.open
    }
    HoverHandler {
        id: hover
    }

    HoverPopup {
        id: popup
        owner: root
        ownerHovered: hover.hovered
        edge: Edges.Right

        Item {
            implicitWidth: 380
            implicitHeight: body.implicitHeight

            ColumnLayout {
                id: body
                width: parent.width
                spacing: 12

                PanelHeader {
                    glyph: root.active ? 0xf06e8 : 0xf06e9
                    caption: "Screen"
                    title: "When you're away"
                }
                Headline {
                    lead: "Stay awake"
                    value: root.active ? "On" : "Off"
                    valueColor: root.active ? Theme.accent : Theme.textDim
                    note: root.active ? "Won't lock or turn off by itself" : "Locks and turns off when idle"
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    ModeRow {
                        glyph: 0xf06e9
                        name: "Normal"
                        badgeColor: Theme.sage
                        selected: !root.active
                        onClicked: root.active = false
                    }
                    ModeRow {
                        glyph: 0xf06e8
                        name: "Stay awake"
                        selected: root.active
                        onClicked: root.active = true
                    }
                }
            }
        }
    }
}
