import QtQuick
import qs.config
import qs.services

// A large, light clock with the date under it, as on the lock and login screens.
Column {
    spacing: 4

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Time.timeText
        color: Theme.colors.text
        font.family: Theme.fonts.sans
        font.pixelSize: 96
        font.weight: Font.Normal
        font.letterSpacing: 2
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Time.longDateText
        color: Theme.colors.subtext
        font.family: Theme.fonts.sans
        font.pixelSize: Theme.fonts.px(15)
    }
}
