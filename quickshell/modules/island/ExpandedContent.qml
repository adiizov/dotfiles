import QtQuick
import qs.config
import qs.services
import qs.components

// Expanded state: the clock in the middle, a live slot on the left and quick buttons on
// the right. The clock is anchored to the true center so the sides can't push it
// off-balance.
//
// The left slot shows what you're doing now: music that's playing, else a running timer,
// else paused music, else the Arch tile (power menu).
Item {
    id: root

    property bool shown: false

    signal controlCenterRequested

    readonly property real sideWidth: (width - clock.width) / 2 - 2 * Theme.island.padding

    readonly property string slot: {
        if (Media.isPlaying)
            return "media";
        if (Countdown.running)
            return "timer";
        if (Media.hasTrack)
            return "media";
        return "idle";
    }

    opacity: shown ? 1 : 0
    visible: opacity > 0
    scale: shown ? 1 : 0.96

    Behavior on opacity {
        MotionAnimation {
            duration: Theme.motion.fast
        }
    }

    Behavior on scale {
        MotionAnimation {}
    }

    Item {
        anchors.left: parent.left
        anchors.leftMargin: Theme.island.padding
        anchors.verticalCenter: parent.verticalCenter
        width: root.sideWidth
        visible: opacity > 0

        Behavior on opacity {
            MotionAnimation {
                duration: Theme.motion.fast
            }
        }

        height: media.implicitHeight
        opacity: root.slot === "media" ? 1 : 0

        MediaSection {
            id: media
            anchors.fill: parent
        }
    }

    Item {
        anchors.left: parent.left
        anchors.leftMargin: Theme.island.padding
        anchors.verticalCenter: parent.verticalCenter
        width: root.sideWidth
        visible: opacity > 0

        Behavior on opacity {
            MotionAnimation {
                duration: Theme.motion.fast
            }
        }

        height: 52
        opacity: root.slot === "timer" ? 1 : 0

        TimerSlot {
            anchors.fill: parent
        }
    }

    Item {
        anchors.left: parent.left
        anchors.leftMargin: Theme.island.padding
        anchors.verticalCenter: parent.verticalCenter
        width: root.sideWidth
        visible: opacity > 0

        Behavior on opacity {
            MotionAnimation {
                duration: Theme.motion.fast
            }
        }

        height: idle.implicitHeight
        opacity: root.slot === "idle" ? 1 : 0

        IdleSection {
            id: idle
            anchors.fill: parent
        }
    }

    ClockSection {
        id: clock
        anchors.centerIn: parent
    }

    QuickButtons {
        anchors.right: parent.right
        anchors.rightMargin: Theme.island.padding + 3 // room for the volume ring
        anchors.verticalCenter: parent.verticalCenter
        onControlCenterRequested: root.controlCenterRequested()
    }
}
