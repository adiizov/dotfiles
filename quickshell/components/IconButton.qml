import QtQuick
import qs.config

// A round, hover-highlighted button around any icon.
// Being a MouseArea, it takes the click, so the island underneath doesn't toggle its pin.
MouseArea {
    id: root

    default property alias icon: iconHolder.data
    property int size: 28

    implicitWidth: size
    implicitHeight: size
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: Theme.colors.surfaceHover
        opacity: root.containsMouse ? 1 : 0

        Behavior on opacity {
            MotionAnimation {
                duration: Theme.motion.fast
            }
        }
    }

    Item {
        id: iconHolder
        anchors.centerIn: parent
        width: childrenRect.width
        height: childrenRect.height
        scale: root.pressed ? 0.88 : 1

        Behavior on scale {
            MotionAnimation {
                duration: Theme.motion.fast
            }
        }
    }
}
