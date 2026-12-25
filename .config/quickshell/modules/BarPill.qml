import QtQuick
import qs

// Rounded highlight behind a bar item while it's hovered or its panel is open. Goes inside the
// item as a child (not inside a layout, which would try to position it).
Rectangle {
    property bool active: false
    readonly property alias hovered: pillHover.hovered

    z: -1
    anchors.centerIn: parent
    width: parent.width + 16
    height: 30
    radius: 15
    color: active ? Theme.surfaceHigh : hovered ? Theme.surface : "transparent"
    Behavior on color { ColorAnimation { duration: 150 } }

    HoverHandler {
        id: pillHover
    }
}
