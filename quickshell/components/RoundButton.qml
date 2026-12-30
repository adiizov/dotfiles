import QtQuick
import qs.config

// A round quick button, filled with the accent while `active`. Holds any icon.
MouseArea {
    id: root

    default property alias icon: holder.data
    property bool active: false
    property int size: 36
    // Icon color to use, so icons can follow the fill.
    readonly property color foreground: active ? Theme.colors.accentText : Theme.colors.text

    implicitWidth: size
    implicitHeight: size
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        scale: root.pressed ? 0.92 : 1
        color: root.active ? Theme.colors.accent : (root.containsMouse ? Theme.colors.surfaceHover : Theme.colors.surface)

        Behavior on color {
            ColorAnimation {
                duration: Theme.motion.fast
            }
        }

        Behavior on scale {
            MotionAnimation {
                duration: Theme.motion.fast
            }
        }
    }

    Item {
        id: holder
        anchors.centerIn: parent
        width: childrenRect.width
        height: childrenRect.height
    }
}
