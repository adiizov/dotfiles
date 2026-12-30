import QtQuick
import qs.config
import qs.services
import qs.components

// The large clock with the date underneath. Clicking it opens the calendar.
MouseArea {
    id: root

    implicitWidth: column.implicitWidth
    implicitHeight: column.implicitHeight
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: Panels.open("calendar")

    Column {
        id: column
        spacing: 0
        scale: root.pressed ? 0.96 : 1

        Behavior on scale {
            MotionAnimation {
                duration: Theme.motion.fast
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Time.timeText
            color: Theme.colors.text
            font.family: Theme.fonts.mono
            font.pixelSize: Theme.fonts.px(28)
            font.weight: Font.Medium
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Time.dateText
            color: root.containsMouse ? Theme.colors.accent : Theme.colors.subtext
            font.family: Theme.fonts.sans
            font.pixelSize: Theme.fonts.px(11)

            Behavior on color {
                ColorAnimation {
                    duration: Theme.motion.fast
                }
            }
        }
    }
}
