import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import qs

// The panel's main card: deep amber with a lighter wave on the right. Children are stacked in a
// column; `waveStart` is where the wave begins (0–1 of the width).
Rectangle {
    id: hero

    default property alias content: column.data
    property alias spacing: column.spacing
    property real waveStart: 0.68

    Layout.fillWidth: true
    implicitHeight: column.implicitHeight + 32
    radius: 20
    color: Theme.container

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeWidth: -1
            fillColor: Theme.containerHigh

            PathSvg {
                path: {
                    const w = hero.width, h = hero.height, r = hero.radius, s = w * hero.waveStart;
                    return `M ${s} 0 C ${s - 34} ${h * 0.25} ${s + 14} ${h * 0.38} ${s - 4} ${h * 0.55}`
                         + ` C ${s - 20} ${h * 0.75} ${s + 48} ${h * 0.78} ${s + 40} ${h}`
                         + ` L ${w - r} ${h} A ${r} ${r} 0 0 0 ${w} ${h - r}`
                         + ` L ${w} ${r} A ${r} ${r} 0 0 0 ${w - r} 0 Z`;
                }
            }
        }
    }
    ColumnLayout {
        id: column
        anchors.fill: parent
        anchors.margins: 16
        spacing: 8
    }
}
