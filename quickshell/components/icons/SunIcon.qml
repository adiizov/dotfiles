import QtQuick
import qs.config

// A sun whose rays grow with `level` (0..1), so the icon itself shows how bright it is.
Item {
    id: root

    property real level: 1
    property color color: Theme.colors.text

    readonly property int rayCount: 8

    implicitWidth: 16
    implicitHeight: 16

    Rectangle {
        anchors.centerIn: parent
        width: root.width * 0.4
        height: width
        radius: width / 2
        color: "transparent"
        border.width: 1.6
        border.color: root.color
    }

    Repeater {
        model: root.rayCount

        Rectangle {
            required property int index

            x: (root.width - width) / 2
            y: 0
            width: 1.6
            height: root.height * (0.1 + 0.1 * root.level)
            radius: width / 2
            color: root.color
            opacity: 0.45 + 0.55 * root.level
            transform: Rotation {
                origin.x: 0.8
                origin.y: root.height / 2
                angle: index * 360 / root.rayCount
            }
        }
    }
}
