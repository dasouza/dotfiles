import QtQuick
import qs
import qs.services

// Sound spectrum as rounded bars growing from the bottom; they sink back when the music stops.
Item {
    id: bars

    property color color: Theme.accent
    property int gap: 3
    property int minimum: 0 // height of a silent bar

    visible: Spectrum.available

    Row {
        anchors.fill: parent
        spacing: bars.gap

        Repeater {
            model: Spectrum.count

            Item {
                required property int index
                width: (bars.width - bars.gap * (Spectrum.count - 1)) / Spectrum.count
                height: bars.height

                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: Math.max(bars.minimum, bars.height * (bars.visible ? Spectrum.levels[parent.index] : 0))
                    radius: Math.min(width, height) / 2
                    color: bars.color
                    Behavior on height {
                        enabled: !Spectrum.running
                        NumberAnimation { duration: 400; easing.type: Easing.OutCubic }
                    }
                }
            }
        }
    }
}
