import QtQuick
import qs.config

// "Do not disturb": a ring with a dash through the middle.
Item {
    id: root

    property color color: Theme.colors.text

    implicitWidth: 14
    implicitHeight: 14

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: "transparent"
        border.width: 1.6
        border.color: root.color
    }

    Rectangle {
        anchors.centerIn: parent
        width: root.width * 0.5
        height: 1.6
        radius: height / 2
        color: root.color
    }
}
