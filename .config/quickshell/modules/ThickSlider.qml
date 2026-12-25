import QtQuick
import qs

// Chunky level slider: filled block, upright handle, and the remaining track with an end dot.
// It only reports drags through `moved`; the owner updates `value`.
Item {
    id: slider

    property real value: 0 // 0–1
    property color fill: Theme.accent
    property color trackColor: Theme.surfaceHigh
    property color ink: Theme.accentText
    property int glyph: 0
    // Live level (0–1) drawn along the bottom of the block; negative hides it.
    property real peak: -1
    readonly property alias pressed: area.pressed
    signal moved(real value)

    readonly property real handleX: (width - 6) * Math.max(0, Math.min(1, value))

    implicitHeight: 40

    Rectangle {
        width: Math.max(0, slider.handleX - 5)
        height: parent.height - 8
        anchors.verticalCenter: parent.verticalCenter
        topLeftRadius: 11
        bottomLeftRadius: 11
        topRightRadius: 4
        bottomRightRadius: 4
        color: slider.fill

        Text {
            visible: slider.glyph !== 0 && parent.width > 34
            anchors.left: parent.left
            anchors.leftMargin: 11
            anchors.verticalCenter: parent.verticalCenter
            text: slider.glyph ? String.fromCodePoint(slider.glyph) : ""
            color: slider.ink
            font.family: Theme.font
            font.pixelSize: 16
        }
    }
    Rectangle {
        x: slider.handleX + 11
        width: Math.max(0, parent.width - x)
        height: parent.height - 8
        anchors.verticalCenter: parent.verticalCenter
        topLeftRadius: 4
        bottomLeftRadius: 4
        topRightRadius: 11
        bottomRightRadius: 11
        color: slider.trackColor

        Rectangle {
            visible: parent.width > 24
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            width: 6
            height: 6
            radius: 3
            color: slider.fill
        }
    }
    Rectangle {
        visible: slider.peak >= 0
        x: 11
        y: parent.height - 10
        width: (parent.width - 22) * Math.max(0, Math.min(1, slider.peak))
        height: 3
        radius: 1.5
        color: Theme.good
    }
    Rectangle {
        x: slider.handleX
        width: 6
        height: parent.height
        radius: 3
        color: slider.fill
    }

    MouseArea {
        id: area
        anchors.fill: parent
        preventStealing: true
        cursorShape: Qt.PointingHandCursor

        function report(x) {
            slider.moved(Math.max(0, Math.min(1, (x - 3) / (width - 6))));
        }
        onPressed: mouse => report(mouse.x)
        onPositionChanged: mouse => report(mouse.x)
    }
}
