import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.services

// Output volume and mic. Scroll over either icon to change its level, click to mute, right-click
// for pavucontrol. Hovering opens a panel to pick devices and set per-app volumes (AudioCard).
// The mic turns yellow while an app is recording.
Item {
    id: root

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    HoverHandler {
        id: hover
    }
    BarPill {
        active: card.open
    }

    RowLayout {
        id: row
        anchors.fill: parent
        spacing: 16

        Repeater {
            model: [false, true] // is it the mic?

            BarItem {
                id: icon
                required property bool modelData
                readonly property var node: modelData ? Audio.source : Audio.sink
                readonly property bool muted: node?.audio?.muted ?? false

                visible: node !== null
                glyph: Audio.volumeGlyph(node)
                label: modelData || muted ? "" : `${Math.round((node?.audio?.volume ?? 0) * 100)}%`
                color: muted ? Theme.urgent
                     : modelData && Audio.recording.length > 0 ? Theme.warning
                     : card.open ? Theme.accent : Theme.text

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: event => {
                        if (event.button === Qt.RightButton)
                            Quickshell.execDetached(["pavucontrol"]);
                        else
                            Audio.toggleMute(icon.node);
                    }
                    onWheel: event => Audio.scroll(icon.node, event.angleDelta.y)
                }
            }
        }
    }

    AudioCard {
        id: card
        owner: root
        ownerHovered: hover.hovered || Audio.adjusting
    }
}
