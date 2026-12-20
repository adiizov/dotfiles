import QtQuick
import QtQuick.Shapes
import qs.config

// Speaker that reflects the actual level: no waves when silent, one when low,
// two when loud, and a cross when muted.
Item {
    id: root

    property real volume: 1 // 0..1
    property bool muted: false
    property color color: Theme.colors.text

    readonly property int waveCount: muted || volume <= 0 ? 0 : volume < 0.5 ? 1 : 2
    readonly property real lineWidth: 1.6
    readonly property real bodyWidth: height * 0.55 // where the cone ends and waves start

    implicitWidth: 18
    implicitHeight: 14

    // Speaker body: a small box flaring into a cone.
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: root.color
            strokeColor: root.color
            strokeWidth: 1
            joinStyle: ShapePath.RoundJoin

            PathPolyline {
                path: {
                    const h = root.height;
                    const w = root.bodyWidth;
                    return [
                        Qt.point(0, h * 0.35),
                        Qt.point(w * 0.4, h * 0.35),
                        Qt.point(w, h * 0.05),
                        Qt.point(w, h * 0.95),
                        Qt.point(w * 0.4, h * 0.65),
                        Qt.point(0, h * 0.65),
                        Qt.point(0, h * 0.35)
                    ];
                }
            }
        }
    }

    // Sound waves.
    Repeater {
        model: 2

        Shape {
            id: wave

            required property int index

            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            visible: index < root.waveCount

            ShapePath {
                strokeColor: root.color
                strokeWidth: root.lineWidth
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap

                PathAngleArc {
                    centerX: root.bodyWidth
                    centerY: root.height / 2
                    radiusX: root.height * (0.3 + wave.index * 0.25)
                    radiusY: radiusX
                    startAngle: -50
                    sweepAngle: 100
                    moveToStart: true
                }
            }
        }
    }

    // Mute cross.
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        visible: root.muted

        ShapePath {
            id: cross

            readonly property real left: root.bodyWidth + root.height * 0.2
            readonly property real right: root.width - root.lineWidth
            readonly property real top: root.height * 0.3
            readonly property real bottom: root.height * 0.7

            strokeColor: root.color
            strokeWidth: root.lineWidth
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            startX: cross.left
            startY: cross.top
            PathLine { x: cross.right; y: cross.bottom }
            PathMove { x: cross.right; y: cross.top }
            PathLine { x: cross.left; y: cross.bottom }
        }
    }
}
