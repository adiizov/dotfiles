import QtQuick
import qs.config
import qs.services
import qs.components

// Resting state: the time in the middle, with what's going on right now at its sides:
// a privacy dot while the mic records or the screen is shared, the cover while music
// plays on the left, the equalizer on the right. The island sizes itself to this row.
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

    EqualizerBars {
        anchors.verticalCenter: parent.verticalCenter
        active: root.playing && root.shown
        visible: root.playing
        maxHeight: 14
        color: Media.tint
    }
}
