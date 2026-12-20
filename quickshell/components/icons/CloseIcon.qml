import QtQuick
import QtQuick.Shapes
import qs.config

// A thin ×.
Item {
    id: root

    property color color: Theme.colors.text

    implicitWidth: 10
    implicitHeight: 10

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.color
            strokeWidth: 1.4
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            startX: 0
            startY: 0
            PathLine { x: root.width; y: root.height }
            PathMove { x: root.width; y: 0 }
            PathLine { x: 0; y: root.height }
        }
    }
}
