import QtQuick
import QtQuick.Shapes
import qs.config

// Log out: a door frame open on the right, with an arrow leaving through it.
Item {
    id: root

    property color color: Theme.colors.text

    readonly property real lineWidth: 1.8
    readonly property real half: lineWidth / 2

    implicitWidth: 16
    implicitHeight: 16

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        // Door frame: top, left side and bottom, with rounded corners.
        ShapePath {
            strokeColor: root.color
            strokeWidth: root.lineWidth
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            startX: root.width * 0.55
            startY: root.half
            PathLine { x: root.half + 2; y: root.half }
            PathQuad { x: root.half; y: root.half + 2; controlX: root.half; controlY: root.half }
            PathLine { x: root.half; y: root.height - root.half - 2 }
            PathQuad { x: root.half + 2; y: root.height - root.half; controlX: root.half; controlY: root.height - root.half }
            PathLine { x: root.width * 0.55; y: root.height - root.half }
        }

        // Arrow pointing right, out of the door.
        ShapePath {
            strokeColor: root.color
            strokeWidth: root.lineWidth
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            startX: root.width * 0.35
            startY: root.height / 2
            PathLine { x: root.width - root.half; y: root.height / 2 }
            PathMove { x: root.width * 0.72; y: root.height * 0.25 }
            PathLine { x: root.width - root.half; y: root.height / 2 }
            PathLine { x: root.width * 0.72; y: root.height * 0.75 }
        }
    }
}
