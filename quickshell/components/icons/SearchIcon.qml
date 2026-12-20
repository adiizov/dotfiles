import QtQuick
import QtQuick.Shapes
import qs.config

// A magnifying glass: a ring with a short handle to the lower right.
Item {
    id: root

    property color color: Theme.colors.text

    readonly property real lineWidth: 1.6
    readonly property real ringRadius: width * 0.34
    readonly property point ringCenter: Qt.point(ringRadius + lineWidth / 2, ringRadius + lineWidth / 2)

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
                centerX: root.ringCenter.x
                centerY: root.ringCenter.y
                radiusX: root.ringRadius
                radiusY: root.ringRadius
                startAngle: 0
                sweepAngle: 360
            }
        }

        // The handle starts on the ring at 45° and runs to the corner.
        ShapePath {
            strokeColor: root.color
            strokeWidth: root.lineWidth
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            startX: root.ringCenter.x + root.ringRadius * Math.SQRT1_2
            startY: root.ringCenter.y + root.ringRadius * Math.SQRT1_2
            PathLine {
                x: root.width - root.lineWidth / 2
                y: root.height - root.lineWidth / 2
            }
        }
    }
}
