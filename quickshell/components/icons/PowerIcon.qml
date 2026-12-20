import QtQuick
import QtQuick.Shapes
import qs.config

// The power symbol: a ring open at the top with a line through the gap.
Item {
    id: root

    property color color: Theme.colors.text

    readonly property real lineWidth: 1.8
    readonly property real ringRadius: width / 2 - lineWidth / 2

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

            // Ring, leaving a 70° gap at the top (-90° is straight up).
            PathAngleArc {
                centerX: root.width / 2
                centerY: root.height / 2 + root.lineWidth / 2
                radiusX: root.ringRadius
                radiusY: root.ringRadius
                startAngle: -90 + 35
                sweepAngle: 360 - 70
            }
        }

        ShapePath {
            strokeColor: root.color
            strokeWidth: root.lineWidth
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            startX: root.width / 2
            startY: root.lineWidth / 2
            PathLine {
                x: root.width / 2
                y: root.height * 0.5
            }
        }
    }
}
