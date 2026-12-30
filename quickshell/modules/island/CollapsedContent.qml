import QtQuick
import qs.config
import qs.services
import qs.components

// Resting state: the time in the middle, with what's going on right now at its sides:
// a privacy dot while the mic records or the screen is shared, the cover while music
// plays on the left; on the right a running timer, otherwise the equalizer. The island sizes itself to this row.
Row {
    id: root

    property bool shown: true

    readonly property bool playing: Media.isPlaying

    spacing: 10
    opacity: shown ? 1 : 0
    visible: opacity > 0

    Behavior on opacity {
        MotionAnimation {
            duration: Theme.motion.fast
        }
    }

    // --- Left ---

    // Privacy dots: orange while the mic records, red while the screen is shared.
    Row {
        anchors.verticalCenter: parent.verticalCenter
        visible: Privacy.micInUse || Privacy.screencast
        spacing: 4

        Repeater {
            model: [Privacy.micInUse ? Theme.colors.warning : null, Privacy.screencast ? Theme.colors.critical : null].filter(c => c !== null)

            Rectangle {
                required property color modelData
                width: 7
                height: 7
                radius: 3.5
                color: modelData
            }
        }
    }

    SmoothClippingRectangle {
        anchors.verticalCenter: parent.verticalCenter
        visible: root.playing && Media.artUrl !== ""
        width: 20
        height: 20
        radius: 6
        color: Theme.colors.surface

        Image {
            anchors.fill: parent
            source: parent.visible ? Media.artUrl : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            sourceSize: Qt.size(40, 40)
        }
    }

    // --- Middle ---

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: Time.timeText
        color: Theme.colors.text
        font.family: Theme.fonts.mono
        font.pixelSize: Theme.fonts.px(15)
        font.weight: Font.Medium
    }

    // --- Right ---

    // A running timer or stopwatch takes the right side from the equalizer.
    Row {
        anchors.verticalCenter: parent.verticalCenter
        visible: Countdown.running
        spacing: 5

        ProgressRing {
            anchors.verticalCenter: parent.verticalCenter
            width: 14
            height: 14
            lineWidth: 2.5
            color: Theme.colors.warning
            value: Countdown.stopwatch ? (Countdown.seconds % 60) / 60 : 1 - Countdown.progress
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Countdown.label
            color: Theme.colors.warning
            font.family: Theme.fonts.mono
            font.pixelSize: Theme.fonts.px(13)
            font.weight: Font.Medium
        }
    }

    EqualizerBars {
        anchors.verticalCenter: parent.verticalCenter
        active: root.playing && root.shown && !Countdown.running
        visible: root.playing && !Countdown.running
        maxHeight: 14
        color: Media.tint
    }
}
