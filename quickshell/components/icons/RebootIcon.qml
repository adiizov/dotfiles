import QtQuick
import QtQuick.Shapes
import qs.config

// A circular arrow: most of a ring, with an arrowhead at its open end.
Item {
    id: root

    property color color: Theme.colors.text

    readonly property real lineWidth: 1.8
    readonly property real ringRadius: width / 2 - lineWidth
    readonly property point center: Qt.point(width / 2, height / 2)
    // The arc ends at the top right (-60°); the arrowhead sits there.
    readonly property real endAngle: -60 * Math.PI / 180
    readonly property point tip: Qt.point(center.x + ringRadius * Math.cos(endAngle), center.y + ringRadius * Math.sin(endAngle))

    implicitWidth: 16
    implicitHeight: 16

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.color
            strokeWidth: root.lineWidth
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            PathAngleArc {
                centerX: root.center.x
                centerY: root.center.y
                radiusX: root.ringRadius
                radiusY: root.ringRadius
                startAngle: -60
                sweepAngle: -290 // counterclockwise, leaving a gap before the start
            }
        }

        // Arrowhead: two short strokes meeting at the arc's end.
        ShapePath {
            strokeColor: root.color
            strokeWidth: root.lineWidth
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            startX: root.tip.x - root.width * 0.3
            startY: root.tip.y - root.height * 0.05
            PathLine {
                x: root.tip.x
                y: root.tip.y
            }
            PathLine {
                x: root.tip.x + root.width * 0.03
                y: root.tip.y - root.height * 0.3
            }
        }
    }
}
