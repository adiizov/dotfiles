import QtQuick
import QtQuick.Shapes
import qs.config

// A crescent moon: the outer edge of a circle, closed by a shallower arc on the inside.
Item {
    id: root

    property color color: Theme.colors.text

    readonly property real radius: Math.min(width, height) / 2
    readonly property point center: Qt.point(width / 2, height / 2)
    // The horns sit 60° above and below the right-hand side of the circle.
    readonly property point topHorn: Qt.point(center.x + radius * 0.5, center.y - radius * 0.866)
    readonly property point bottomHorn: Qt.point(center.x + radius * 0.5, center.y + radius * 0.866)

    implicitWidth: 14
    implicitHeight: 14

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: root.color
            strokeColor: "transparent"

            startX: root.topHorn.x
            startY: root.topHorn.y

            // Outer edge: the long way round, through the left side.
            PathArc {
                x: root.bottomHorn.x
                y: root.bottomHorn.y
                radiusX: root.radius
                radiusY: root.radius
                useLargeArc: true
                direction: PathArc.Counterclockwise
            }

            // Inner edge: back up, bulging left but less, which carves out the crescent.
            PathArc {
                x: root.topHorn.x
                y: root.topHorn.y
                radiusX: root.radius * 0.95
                radiusY: root.radius * 0.95
                direction: PathArc.Clockwise
            }
        }
    }
}
