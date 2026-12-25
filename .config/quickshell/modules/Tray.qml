import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs

// Tray apps tucked into a panel: hovering the chevron shows them. Click an app to
// open it, right-click for its menu.
// Hidden when no app has a tray icon.
Text {
    id: root
    // The app whose menu is showing; the menu is a separate window, so the panel has to wait for it.
    property var menuOwner: null

    visible: SystemTray.items.values.length > 0
    text: String.fromCodePoint(popup.open ? 0xf0143 : 0xf0140)
    color: popup.open ? Theme.accent : Theme.text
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
        busy: root.menuOwner !== null
        edge: Edges.Right

        Item {
            implicitWidth: 380
            implicitHeight: body.implicitHeight

            ColumnLayout {
                id: body
                width: parent.width
                spacing: 12

                PanelHeader {
                    glyph: 0xf003b
                    caption: "System tray"
                    title: "Apps in the background"
                }
                Headline {
                    lead: "Running"
                    value: String(SystemTray.items.values.length)
                    note: "Click opens · Right-click for the menu"
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Repeater {
                        model: SystemTray.items.values

                        Rectangle {
                            id: item
                            required property var modelData

                            Layout.fillWidth: true
                            implicitHeight: 48
                            radius: 24
                            color: itemMouse.containsMouse ? Theme.surfaceHigh : Theme.surface

                            QsMenuAnchor {
                                id: menu
                                menu: item.modelData.menu
                                anchor.item: item
                                anchor.edges: Edges.Bottom | Edges.Left
                                anchor.gravity: Edges.Bottom | Edges.Right
                                onOpened: root.menuOwner = item
                                onClosed: if (root.menuOwner === item) root.menuOwner = null
                            }
                            Component.onDestruction: if (root.menuOwner === item) root.menuOwner = null

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 14
                                anchors.rightMargin: 16
                                spacing: 14

                                IconImage {
                                    source: item.modelData.icon
                                    implicitSize: 22
                                }
                                SansText {
                                    Layout.fillWidth: true
                                    text: item.modelData.title || item.modelData.tooltipTitle || item.modelData.id
                                }
                                CapsLabel {
                                    visible: item.modelData.status === Status.NeedsAttention
                                    text: "Needs attention"
                                    color: Theme.warning
                                }
                            }
                            MouseArea {
                                id: itemMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                onClicked: event => {
                                    if (event.button === Qt.LeftButton && !item.modelData.onlyMenu) {
                                        item.modelData.activate();
                                        popup.open = false;
                                    } else if (item.modelData.hasMenu) {
                                        menu.open();
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
