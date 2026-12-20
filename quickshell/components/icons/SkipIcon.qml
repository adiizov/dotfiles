import QtQuick
import QtQuick.Shapes
import qs.config

// "Next track" glyph: a triangle against a bar. Set `backward` for "previous track".
Item {
    id: root

    property bool backward: false
    property color color: Theme.colors.text

    implicitWidth: 12
    implicitHeight: 12

    // Draw "next" once and mirror it for "previous".
    transform: Scale {
        origin.x: root.width / 2
        xScale: root.backward ? -1 : 1
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: root.color
            strokeColor: root.color
            strokeWidth: 1.2
            joinStyle: ShapePath.RoundJoin

            startX: 0
            startY: root.height * 0.08
            PathLine { x: root.width * 0.72; y: root.height / 2 }
            PathLine { x: 0; y: root.height * 0.92 }
            PathLine { x: 0; y: root.height * 0.08 }
        }
    }

    Rectangle {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: root.width * 0.18
        height: root.height * 0.9
        radius: width / 2
        color: root.color
    }
}
