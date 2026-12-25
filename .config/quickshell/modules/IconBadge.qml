import QtQuick
import QtQuick.Shapes
import qs

// Icon on a pastel shape: a rounded square, or a flower with `lobes` petals.
Item {
    id: badge

    property int glyph: 0
    property color color: Theme.accent
    property color ink: Theme.badgeInk
    property int lobes: 0
    property real size: 40

    implicitWidth: size
    implicitHeight: size

    Rectangle {
        anchors.fill: parent
        visible: badge.lobes === 0
        radius: badge.size * 0.32
        color: badge.color
    }
    Shape {
        anchors.fill: parent
        visible: badge.lobes > 0
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeWidth: -1
            fillColor: badge.color

            PathPolyline {
                path: {
                    const points = [];
                    const c = badge.size / 2;
                    // Fewer petals can be deeper without looking spiky.
                    const depth = badge.lobes <= 4 ? 0.09 : 0.05;
                    for (let i = 0; i <= 120; i++) {
                        const a = i / 120 * 2 * Math.PI;
                        const r = c * (1 - depth + depth * Math.cos(badge.lobes * a));
                        points.push(Qt.point(c + r * Math.sin(a), c - r * Math.cos(a)));
                    }
                    return points;
                }
            }
        }
    }
    Text {
        anchors.centerIn: parent
        text: badge.glyph ? String.fromCodePoint(badge.glyph) : ""
        color: badge.ink
        font.family: Theme.font
        font.pixelSize: badge.size * 0.48
    }
}
