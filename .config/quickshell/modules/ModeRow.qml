import QtQuick
import QtQuick.Layouts
import qs

// One choice in a panel's list of modes; the one in use is highlighted with a check mark.
Rectangle {
    id: row

    property int glyph
    property string name
    property color badgeColor: Theme.accent
    property bool selected: false
    signal clicked

    Layout.fillWidth: true
    implicitHeight: 58
    radius: 18
    color: selected ? Theme.container : rowHover.hovered ? Theme.surfaceHigh : Theme.surface
    Behavior on color { ColorAnimation { duration: 150 } }

    HoverHandler {
        id: rowHover
        cursorShape: Qt.PointingHandCursor
    }
    TapHandler {
        onTapped: row.clicked()
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 16
        spacing: 12

        IconBadge {
            glyph: row.glyph
            size: 38
            lobes: row.selected ? 8 : 0
            color: row.selected ? row.badgeColor : Theme.track
            ink: row.selected ? Theme.badgeInk : Theme.text
        }
        SansText {
            Layout.fillWidth: true
            text: row.name
            color: row.selected ? Theme.heroText : Theme.text
        }
        Text {
            visible: row.selected
            text: String.fromCodePoint(0xf012c)
            color: Theme.heroText
            font.family: Theme.font
            font.pixelSize: 18
        }
    }
}
