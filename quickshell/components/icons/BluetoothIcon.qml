import QtQuick
import QtQuick.Shapes
import qs.config

// The Bluetooth rune: a vertical stroke with two arrowheads on the right.
Item {
    id: root

    property color color: Theme.colors.text

    implicitWidth: 10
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

            PathPolyline {
                path: {
                    const w = root.width;
                    const h = root.height;
                    return [
                        Qt.point(w * 0.1, h * 0.28),
                        Qt.point(w * 0.85, h * 0.72),
                        Qt.point(w * 0.48, h * 0.95),
                        Qt.point(w * 0.48, h * 0.05),
                        Qt.point(w * 0.85, h * 0.28),
                        Qt.point(w * 0.1, h * 0.72)
                    ];
                }
            }
        }
    }
}
