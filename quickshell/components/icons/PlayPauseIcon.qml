import QtQuick
import QtQuick.Shapes
import qs.config

// Shows "pause" while playing and "play" otherwise, i.e. what a click will do.
Item {
    id: root

    property bool playing: false
    property color color: Theme.colors.text

    implicitWidth: 14
    implicitHeight: 14

    // Pause: two rounded bars.
    Row {
        anchors.centerIn: parent
        spacing: root.width * 0.22
        visible: root.playing

        Repeater {
            model: 2

            Rectangle {
                width: root.width * 0.28
                height: root.height * 0.9
                radius: width / 3
                color: root.color
            }
        }
    }

    // Play: a triangle, nudged right so it looks optically centered.
    Shape {
        anchors.fill: parent
        anchors.leftMargin: root.width * 0.12
        preferredRendererType: Shape.CurveRenderer
        visible: !root.playing

        ShapePath {
            fillColor: root.color
            strokeColor: root.color
            strokeWidth: 1.5
            joinStyle: ShapePath.RoundJoin

            startX: 0
            startY: root.height * 0.05
            PathLine { x: root.width * 0.8; y: root.height / 2 }
            PathLine { x: 0; y: root.height * 0.95 }
            PathLine { x: 0; y: root.height * 0.05 }
        }
    }
}
