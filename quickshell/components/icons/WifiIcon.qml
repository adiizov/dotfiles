import QtQuick
import QtQuick.Shapes
import qs.config

// Wi-Fi fan drawn as vectors, so it tints to any color and stays crisp at any size.
// Arcs light up with `strength`, which turns the icon into a signal meter.
Item {
    id: root

    property real strength: 1 // 0..1
    property color color: Theme.colors.text
    property color dimColor: Theme.colors.muted

    // Strength needed to light each arc, innermost first.
    readonly property list<real> thresholds: [0.0, 0.4, 0.7]

    readonly property real lineWidth: 2
    readonly property point apex: Qt.point(width / 2, height - lineWidth / 2)

    implicitWidth: 18
    implicitHeight: 14

    Repeater {
        model: root.thresholds.length

        Shape {
            id: arc

            required property int index
            readonly property real radius: (root.height - root.lineWidth) * (index + 1) / root.thresholds.length

            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeWidth: root.lineWidth
                strokeColor: root.strength > root.thresholds[arc.index] ? root.color : root.dimColor
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap

                PathAngleArc {
                    centerX: root.apex.x
                    centerY: root.apex.y
                    radiusX: arc.radius
                    radiusY: arc.radius
                    startAngle: -135
                    sweepAngle: 90
                    moveToStart: true
                }
            }
        }
    }
}
