import QtQuick
import qs.config
import qs.services
import qs.components

// Resting state: the time, with dancing bars beside it while music plays.
Row {
    id: root

    property bool shown: true

    spacing: 10
    opacity: shown ? 1 : 0
    visible: opacity > 0

    Behavior on opacity {
        MotionAnimation {
            duration: Theme.motion.fast
        }
    }

    EqualizerBars {
        anchors.verticalCenter: parent.verticalCenter
        active: Media.isPlaying && root.shown
        visible: Media.isPlaying
        maxHeight: 14
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: Time.timeText
        color: Theme.colors.text
        font.family: Theme.fonts.mono
        font.pixelSize: Theme.fonts.px(15)
        font.weight: Font.Medium
    }
}
