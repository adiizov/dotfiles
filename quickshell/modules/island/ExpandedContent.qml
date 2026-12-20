import QtQuick
import qs.config
import qs.services
import qs.components

// Expanded state: media on the left, a large clock in the middle, status on the right.
// The clock is anchored to the true center so the side sections can't push it off-balance.
Item {
    id: root

    property bool shown: false

    signal controlCenterRequested

    readonly property real sideWidth: (width - clock.width) / 2 - 2 * Theme.island.padding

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

    // Left side: the player when there is one, otherwise a greeting.
    MediaSection {
        anchors.left: parent.left
        anchors.leftMargin: Theme.island.padding
        anchors.verticalCenter: parent.verticalCenter
        width: root.sideWidth
        opacity: Media.hasPlayer ? 1 : 0
        visible: opacity > 0

        Behavior on opacity {
            MotionAnimation {
                duration: Theme.motion.fast
            }
        }
    }

    IdleSection {
        anchors.left: parent.left
        anchors.leftMargin: Theme.island.padding
        anchors.verticalCenter: parent.verticalCenter
        width: root.sideWidth
        opacity: Media.hasPlayer ? 0 : 1
        visible: opacity > 0

        Behavior on opacity {
            MotionAnimation {
                duration: Theme.motion.fast
            }
        }
    }

    ClockSection {
        id: clock
        anchors.centerIn: parent
    }

    StatusSection {
        anchors.right: parent.right
        anchors.rightMargin: Theme.island.padding
        anchors.verticalCenter: parent.verticalCenter
        onClicked: root.controlCenterRequested()
    }
}
