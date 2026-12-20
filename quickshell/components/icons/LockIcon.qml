import QtQuick
import QtQuick.Shapes
import qs.config

// A padlock: a rounded body with a shackle arching over it.
Item {
    id: root

    property color color: Theme.colors.text

    readonly property real lineWidth: 1.8
    readonly property real bodyTop: height * 0.45
    readonly property real shackleRadius: width * 0.27

    implicitWidth: 16
    implicitHeight: 18

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        // Shackle: two short legs joined by a half circle.
        ShapePath {
            strokeColor: root.color
            strokeWidth: root.lineWidth
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            startX: root.width / 2 - root.shackleRadius
            startY: root.bodyTop
            PathLine {
                x: root.width / 2 - root.shackleRadius
                y: root.lineWidth / 2 + root.shackleRadius
            }
            PathArc {
                x: root.width / 2 + root.shackleRadius
                y: root.lineWidth / 2 + root.shackleRadius
                radiusX: root.shackleRadius
                radiusY: root.shackleRadius
            }
            PathLine {
                x: root.width / 2 + root.shackleRadius
                y: root.bodyTop
            }
        }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: parent.height - root.bodyTop
        radius: height * 0.25
        color: root.color
    }
}
