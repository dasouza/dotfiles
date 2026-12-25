import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs

// Tray apps tucked into a panel: click the chevron to show or hide them. In the panel, click an
// app to open it and right-click for its menu.
// Hidden when no app has a tray icon.
Text {
    id: root
    property bool expanded: false

    visible: SystemTray.items.values.length > 0
    text: String.fromCodePoint(expanded ? 0xf0143 : 0xf0140)
    color: expanded ? Theme.accent : Theme.text
    font.family: Theme.font
    font.pixelSize: Theme.barIconSize

    BarPill {
        active: root.expanded
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.expanded = !root.expanded
    }

    // Driven by the click rather than hover, so the card stays put while an app's
    // right-click menu (a separate window) is open.
    HoverPopup {
        owner: root
        ownerHovered: root.expanded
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
                                        root.expanded = false;
                                    } else if (item.modelData.hasMenu) {
                                        const p = item.mapToItem(null, event.x, event.y);
                                        item.modelData.display(item.QsWindow.window, p.x, p.y);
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
