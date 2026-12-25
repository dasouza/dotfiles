import QtQuick
import QtQuick.Layouts
import qs

// Top line of a panel: badge, caption, and what's going on. Extra items go at the right end.
RowLayout {
    id: header

    property int glyph
    property string caption
    property string title
    property color badgeColor: Theme.accent
    property int lobes: 0

    Layout.fillWidth: true
    spacing: 12

    IconBadge {
        glyph: header.glyph
        color: header.badgeColor
        lobes: header.lobes
    }
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 1

        CapsLabel {
            Layout.fillWidth: true
            text: header.caption
        }
        SansText {
            Layout.fillWidth: true
            text: header.title
        }
    }
}
