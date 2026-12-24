import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import qs
import qs.services

// Mute button, draggable level bar and percentage for one PipeWire node. Scrolling works too.
RowLayout {
    id: slider

    property PwNode node: null
    // Live input level (0–1), drawn as a thin line under the bar; negative hides it.
    property real peak: -1

    readonly property bool muted: node?.audio?.muted ?? false
    // Follows the pointer while dragging instead of waiting for PipeWire to report back.
    property real dragLevel: 0
    readonly property real volume: area.pressed ? dragLevel : node?.audio?.volume ?? 0
    readonly property real level: Math.min(1, volume)

    enabled: node?.audio ? true : false
    opacity: enabled ? 1 : 0.4
    spacing: 10

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => Audio.scroll(slider.node, event.angleDelta.y)
    }

    Text {
        Layout.preferredWidth: 20
        horizontalAlignment: Text.AlignHCenter
        text: String.fromCodePoint(Audio.volumeGlyph(slider.node))
        color: slider.muted ? Theme.urgent : Theme.accent
        font.family: Theme.font
        font.pixelSize: Theme.barFontSize + 2

        MouseArea {
            anchors.fill: parent
            anchors.margins: -4
            cursorShape: Qt.PointingHandCursor
            onClicked: Audio.toggleMute(slider.node)
        }
    }

    Item {
        Layout.fillWidth: true
        implicitHeight: 18

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 6
            radius: 3
            color: Theme.track

            Rectangle {
                width: parent.width * slider.level
                height: parent.height
                radius: parent.radius
                color: slider.muted ? Theme.textDim : Theme.accent
            }
        }
        Rectangle {
            visible: slider.peak >= 0
            anchors.bottom: parent.bottom
            width: parent.width * Math.max(0, Math.min(1, slider.peak))
            height: 2
            radius: 1
            color: Theme.good
        }
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            x: (parent.width - width) * slider.level
            width: 14
            height: 14
            radius: 7
            color: slider.muted ? Theme.textDim : Theme.accent
            border.color: Theme.surface
            border.width: 2
        }

        MouseArea {
            id: area
            anchors.fill: parent
            preventStealing: true
            cursorShape: Qt.PointingHandCursor

            function apply(x) {
                slider.dragLevel = Math.max(0, Math.min(1, (x - 7) / (width - 14)));
                Audio.setVolume(slider.node, slider.dragLevel);
            }
            onPressed: mouse => {
                Audio.adjusting = true;
                apply(mouse.x);
            }
            onPositionChanged: mouse => apply(mouse.x)
            onReleased: Audio.adjusting = false
            onCanceled: Audio.adjusting = false
            // An app's row can disappear mid-drag.
            Component.onDestruction: if (pressed) Audio.adjusting = false
        }
    }

    Text {
        Layout.preferredWidth: 40
        horizontalAlignment: Text.AlignRight
        text: slider.muted ? "Mute" : `${Math.round(slider.volume * 100)}%`
        color: slider.muted ? Theme.textDim : Theme.text
        font.family: Theme.font
        font.pixelSize: Theme.fontSize - 1
    }
}
