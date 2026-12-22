import QtQuick
import qs.config
import qs.services
import qs.components
import qs.components.icons

// Volume, on a tile that mirrors the cover / Arch tile on the left: same size and corners.
// The level fills the tile from the bottom, with the speaker and the number on top.
// Click to open the control center, scroll to change the volume, right-click to mute.
MouseArea {
    id: root

    readonly property real volumeStep: 0.05
    readonly property real level: Audio.muted ? 0 : Math.min(Audio.volume, 1)

    implicitWidth: 52
    implicitHeight: 52
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton

    onWheel: wheel => Audio.changeVolume(wheel.angleDelta.y > 0 ? volumeStep : -volumeStep)
    onClicked: mouse => {
        if (mouse.button === Qt.RightButton)
            Audio.toggleMute();
    }

    SmoothClippingRectangle {
        anchors.fill: parent
        radius: 14
        color: root.containsMouse ? Theme.colors.surfaceHover : Theme.colors.surface
        scale: root.pressed ? 0.94 : 1

        Behavior on scale {
            MotionAnimation {
                duration: Theme.motion.fast
            }
        }

        // The level.
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: parent.height * root.level
            color: Theme.colors.accent
            opacity: 0.22

            Behavior on height {
                MotionAnimation {
                    duration: Theme.motion.fast
                }
            }
        }

        Column {
            anchors.centerIn: parent
            spacing: 3

            SpeakerIcon {
                anchors.horizontalCenter: parent.horizontalCenter
                volume: Audio.volume
                muted: Audio.muted
                color: Audio.muted ? Theme.colors.subtext : Theme.colors.accent
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Audio.muted ? "off" : Math.round(Audio.volume * 100)
                color: Audio.muted ? Theme.colors.subtext : Theme.colors.text
                font.family: Theme.fonts.mono
                font.pixelSize: Theme.fonts.px(11)
            }
        }
    }
}
