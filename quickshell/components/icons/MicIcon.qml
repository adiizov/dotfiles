import QtQuick
import QtQuick.Shapes
import qs.config

// A microphone: a capsule in a cradle on a short stand. Crossed out when muted.
Item {
    id: root

    property bool muted: false
    property color color: Theme.colors.text

    implicitWidth: 14
    implicitHeight: 16

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 0
        width: root.width * 0.42
        height: root.height * 0.62
        radius: width / 2
        color: root.color
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.color
            strokeWidth: 1.6
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            // The cradle around the capsule's lower half, then the stand.
            startX: root.width * 0.1
            startY: root.height * 0.42
            PathArc {
                x: root.width * 0.9
                y: root.height * 0.42
                radiusX: root.width * 0.4
                radiusY: root.height * 0.36
                direction: PathArc.Counterclockwise
            }
            PathMove { x: root.width / 2; y: root.height * 0.8 }
            PathLine { x: root.width / 2; y: root.height * 0.97 }
        }

        ShapePath {
            strokeColor: root.muted ? root.color : "transparent"
            strokeWidth: 1.6
            capStyle: ShapePath.RoundCap
            startX: 0
            startY: 0
            PathLine { x: root.width; y: root.height }
        }
    }
}
