import QtQuick
import Quickshell.Services.Pipewire
import qs
import qs.services

// Level slider for one PipeWire node. Drag or scroll to change it.
ThickSlider {
    id: slider

    property PwNode node: null
    readonly property bool muted: node?.audio?.muted ?? false
    // Follows the pointer while dragging instead of waiting for PipeWire to report back.
    property real dragLevel: 0

    enabled: node?.audio ? true : false
    opacity: !enabled ? 0.4 : muted ? 0.55 : 1
    glyph: Audio.volumeGlyph(node)
    value: pressed ? dragLevel : node?.audio?.volume ?? 0

    onMoved: level => {
        dragLevel = level;
        Audio.setVolume(node, level);
    }
    onPressedChanged: Audio.adjusting = pressed
    // An app's row can disappear mid-drag.
    Component.onDestruction: if (pressed) Audio.adjusting = false

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => Audio.scroll(slider.node, event.angleDelta.y)
    }
}
