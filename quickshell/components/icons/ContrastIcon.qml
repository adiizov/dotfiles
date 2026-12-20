import QtQuick
import qs.config

// Dark and light: a circle outline with its right half filled.
Item {
    id: root

    property color color: Theme.colors.text

    implicitWidth: 16
    implicitHeight: 16

    readonly property real size: Math.min(width, height) * 0.82

    Rectangle {
        anchors.centerIn: parent
        width: root.size
        height: width
        radius: width / 2
        color: "transparent"
        border.width: 1.6
        border.color: root.color
    }

    // The filled half: a full disc, clipped to its right side.
    Item {
        x: root.width / 2
        y: (root.height - root.size) / 2
        width: root.size / 2
        height: root.size
        clip: true

        Rectangle {
            x: -width / 2
            width: root.size
            height: width
            radius: width / 2
            color: root.color
        }
    }
}
