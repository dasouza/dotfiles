import QtQuick
import QtQuick.Shapes
import qs

// Background of a panel attached to the bar: curves flare out at the top to meet the bar, and the
// bottom corners are rounded. Content belongs `inset` in from the sides and `padding` from the top.
Item {
    id: frame

    readonly property int ear: 16
    readonly property int corner: 24
    readonly property int padding: 16
    readonly property int inset: ear + padding

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeWidth: -1
            fillColor: Theme.background

            PathSvg {
                path: {
                    const w = frame.width, h = frame.height, e = frame.ear, r = frame.corner;
                    return `M 0 0 L ${w} 0 A ${e} ${e} 0 0 0 ${w - e} ${e}`
                         + ` L ${w - e} ${h - r} A ${r} ${r} 0 0 1 ${w - e - r} ${h}`
                         + ` L ${e + r} ${h} A ${r} ${r} 0 0 1 ${e} ${h - r}`
                         + ` L ${e} ${e} A ${e} ${e} 0 0 0 0 0 Z`;
                }
            }
        }
    }
}
