import QtQuick
import QtQuick.Layouts
import qs

// Memory / GPU: percentage, used/total and a small history.
PanelCard {
    id: load
    property int glyph
    property color badgeColor
    property string title
    property real percent
    property color percentColor
    property string detail
    property var history
    property color lineColor

    Layout.preferredWidth: 1
    spacing: 6

    RowLayout {
        Layout.fillWidth: true
        spacing: 10

        IconBadge {
            glyph: load.glyph
            color: load.badgeColor
            lobes: 4
            size: 36
        }
        SansText {
            Layout.fillWidth: true
            text: load.title
        }
    }
    BigText {
        text: `${Math.round(load.percent)}%`
        color: load.percentColor
        font.pixelSize: 34
    }
    SansText {
        Layout.fillWidth: true
        text: load.detail
        color: Theme.textDim
        font.pixelSize: 12
        font.weight: Font.Normal
    }
    Sparkline {
        Layout.fillWidth: true
        implicitHeight: 30
        values: load.history
        color: load.lineColor
    }
}
