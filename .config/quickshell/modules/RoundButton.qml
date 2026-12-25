import QtQuick
import qs

// Icon button on a filled circle, or a rounded square with a smaller `radius`.
Rectangle {
    id: button

    property int glyph
    property int size: 40
    property color fill: Theme.surface
    property color ink: Theme.text
    signal clicked

    implicitWidth: size
    implicitHeight: size
    radius: size / 2
    color: fill
    opacity: !enabled ? 0.35 : buttonHover.hovered ? 0.85 : 1

    Text {
        anchors.centerIn: parent
        text: String.fromCodePoint(button.glyph)
        color: button.ink
        font.family: Theme.font
        font.pixelSize: button.size * 0.5
    }
    HoverHandler {
        id: buttonHover
        cursorShape: Qt.PointingHandCursor
    }
    TapHandler {
        onTapped: button.clicked()
    }
}
