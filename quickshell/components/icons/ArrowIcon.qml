import QtQuick
import QtQuick.Shapes
import qs.config

// A left-pointing arrow, used for "back".
Item {
    id: root

    property color color: Theme.colors.text

    implicitWidth: 14
    implicitHeight: 14

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.color
            strokeWidth: 1.6
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            startX: root.width * 0.9
            startY: root.height / 2
            PathLine { x: root.width * 0.1; y: root.height / 2 }
            PathMove { x: root.width * 0.45; y: root.height * 0.15 }
            PathLine { x: root.width * 0.1; y: root.height / 2 }
            PathLine { x: root.width * 0.45; y: root.height * 0.85 }
        }
    }
}
