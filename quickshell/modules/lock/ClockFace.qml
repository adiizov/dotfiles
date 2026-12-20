import QtQuick
import qs.config
import qs.services

// The date over a large clock, as on the lock and login screens.
Column {
    spacing: 0

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Time.longDateText
        color: Theme.colors.subtext
        font.family: Theme.fonts.sans
        font.pixelSize: 20
        font.weight: Font.Medium
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Time.timeText
        color: Theme.colors.text
        font.family: Theme.fonts.sans
        font.pixelSize: 112
        font.weight: Font.DemiBold
    }
}
