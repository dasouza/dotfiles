import QtQuick
import QtQuick.Shapes
import qs

// Line with a shaded area below for a history of percentages, newest at the right.
Item {
    id: spark

    property var values: []
    property int capacity: 60
    property color color: Theme.accent

    readonly property var points: values.map((v, i) => Qt.point(
        width - (values.length - 1 - i) * width / (capacity - 1),
        1.5 + (height - 3) * (1 - Math.max(0, Math.min(100, v)) / 100)))

    implicitHeight: 40

    Shape {
        anchors.fill: parent
        visible: spark.points.length > 1
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeWidth: -1
            fillColor: Qt.alpha(spark.color, 0.18)
            PathPolyline {
                path: spark.points.length > 1
                    ? [Qt.point(spark.points[0].x, spark.height), ...spark.points, Qt.point(spark.width, spark.height)] : []
            }
        }
        ShapePath {
            strokeWidth: 2
            strokeColor: spark.color
            fillColor: "transparent"
            joinStyle: ShapePath.RoundJoin
            capStyle: ShapePath.RoundCap
            PathPolyline {
                path: spark.points
            }
        }
    }
}
