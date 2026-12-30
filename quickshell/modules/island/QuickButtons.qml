import QtQuick
import qs.config
import qs.services
import qs.components
import qs.components.icons

// Right side of the expanded island: round quick buttons. Mic mute (lit while muted), Peace,
// volume (click mutes, scroll changes it, the ring shows the level) and the control center.
Row {
    id: root

    signal controlCenterRequested

    spacing: 8

    RoundButton {
        id: mic
        active: Audio.sourceMuted // lit while the mic is muted, like a mute switch
        onClicked: Audio.toggleSourceMute()

        MicIcon {
            muted: Audio.sourceMuted
            color: mic.foreground
        }
    }

    RoundButton {
        id: peace
        active: Notifications.peace
        onClicked: Notifications.peace = !Notifications.peace

        PeaceIcon {
            color: peace.foreground
        }
    }

    RoundButton {
        id: volume
        active: !Audio.muted
        onClicked: Audio.toggleMute()
        onWheel: wheel => Audio.changeVolume(wheel.angleDelta.y > 0 ? 0.05 : -0.05)

        SpeakerIcon {
            volume: Audio.volume
            muted: Audio.muted
            color: volume.foreground
        }

        // The level, around the button.
        ProgressRing {
            parent: volume
            anchors.centerIn: parent
            width: volume.width + 6
            height: volume.height + 6
            lineWidth: 2
            value: Audio.muted ? 0 : Audio.volume
            color: Theme.colors.accent
            trackColor: "transparent"
        }
    }

    RoundButton {
        id: more
        onClicked: root.controlCenterRequested()

        // Four dots: "everything else".
        Grid {
            columns: 2
            spacing: 3

            Repeater {
                model: 4

                Rectangle {
                    width: 5
                    height: 5
                    radius: 2.5
                    color: more.foreground
                }
            }
        }
    }
}
