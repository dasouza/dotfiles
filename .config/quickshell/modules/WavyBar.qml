import QtQuick
import QtQuick.Shapes
import qs

// Progress line whose filled part is a wave and the rest a thin track ending in a dot.
Item {
    id: bar

    property real value: 0 // 0–1
    property color color: Theme.accent
    property color trackColor: Theme.track
    readonly property real fill: 2 + (width - 4) * Math.max(0, Math.min(1, value))

    implicitHeight: 10

    Rectangle {
        x: Math.min(bar.fill + 5, bar.width)
        width: bar.width - x
        height: 2
        radius: 1
        anchors.verticalCenter: parent.verticalCenter
        color: bar.trackColor
    }
    Rectangle {
        visible: bar.fill < bar.width - 8
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: 4
        height: 4
        radius: 2
        color: bar.color
    }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeWidth: 2.5
            strokeColor: bar.color
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            PathPolyline {
                path: {
                    const points = [];
                    for (let x = 2; x < bar.fill; x += 1.5)
                        points.push(Qt.point(x, bar.height / 2 + 2.5 * Math.sin((x - 2) / 16 * 2 * Math.PI)));
                    // A lone point draws nothing; keep a stub visible near 0.
                    if (points.length < 2)
                        return [Qt.point(2, bar.height / 2), Qt.point(3, bar.height / 2)];
                    return points;
                }
            }
        }
    }
}
