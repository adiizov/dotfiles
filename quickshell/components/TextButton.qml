import QtQuick
import qs.config

// A pill button with a text label. `primary` fills it with the accent color.
MouseArea {
    id: root

    property string text
    property bool primary: false

    implicitWidth: label.implicitWidth + 24
    implicitHeight: 30
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    opacity: enabled ? 1 : 0.45

    SmoothRectangle {
        anchors.fill: parent
        radius: height / 2
        color: {
            if (root.primary)
                return Theme.colors.accent;
            return root.containsMouse ? Theme.colors.surfaceHover : Theme.colors.surface;
        }
        scale: root.pressed ? 0.96 : 1

        Behavior on scale {
            MotionAnimation {
                duration: Theme.motion.fast
            }
        }
    }

    Text {
        id: label
        anchors.centerIn: parent
        text: root.text
        color: root.primary ? Theme.colors.accentText : Theme.colors.text
        font.family: Theme.fonts.sans
        font.pixelSize: Theme.fonts.px(13)
        font.weight: Font.Medium
    }
}
