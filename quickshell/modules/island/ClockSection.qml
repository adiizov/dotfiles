import QtQuick
import qs.config
import qs.services

// The large clock with the date underneath.
Column {
    spacing: 0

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
        color: Theme.colors.subtext
        font.family: Theme.fonts.sans
        font.pixelSize: Theme.fonts.px(11)
    }
}
