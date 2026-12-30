import QtQuick
import qs.config

// A cog: a ring with eight teeth around a small hub. Used for "settings".
Item {
    id: root

    property color color: Theme.colors.text

    readonly property int teeth: 8

    implicitWidth: 16
    implicitHeight: 16

    // Teeth: short bars from the ring's edge out to the icon's edge.
    Repeater {
        model: root.teeth

        Rectangle {
            required property int index

            x: (root.width - width) / 2
            y: 0
            width: root.width * 0.18
            height: root.height * 0.24
            radius: 1
            color: root.color
            transform: Rotation {
                origin.x: root.width * 0.09
                origin.y: root.height / 2
                angle: index * 360 / root.teeth
            }
        }
    }

    // The ring under the teeth.
    Rectangle {
        anchors.centerIn: parent
        width: root.width * 0.66
        height: width
        radius: width / 2
        color: "transparent"
        border.width: root.width * 0.16
        border.color: root.color
    }
}
