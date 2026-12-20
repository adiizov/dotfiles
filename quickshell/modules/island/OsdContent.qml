import QtQuick
import qs.config
import qs.services
import qs.components
import qs.components.icons

// Volume or brightness indicator: an icon, a level bar and the percentage.
// The island shows it for a moment after the level changes.
Item {
    id: root

    property bool shown: false
    property string kind: "volume" // "volume" or "brightness"

    readonly property bool muted: kind === "volume" && Audio.muted
    readonly property real level: kind === "volume" ? (muted ? 0 : Audio.volume) : Brightness.value

    opacity: shown ? 1 : 0
    visible: opacity > 0

    Behavior on opacity {
        MotionAnimation {
            duration: Theme.motion.fast
        }
    }

    // Both icons sit in one fixed-size slot, so the bar doesn't jump when the kind changes.
    Item {
        id: iconSlot
        anchors.left: parent.left
        anchors.leftMargin: Theme.island.padding
        anchors.verticalCenter: parent.verticalCenter
        width: 18
        height: 18

        SpeakerIcon {
            anchors.centerIn: parent
            visible: root.kind === "volume"
            volume: root.level
            muted: root.muted
            color: Theme.colors.accent
        }

        SunIcon {
            anchors.centerIn: parent
            width: 16
            height: 16
            visible: root.kind === "brightness"
            level: root.level
            color: Theme.colors.accent
        }
    }

    Rectangle {
        id: track
        anchors.left: iconSlot.right
        anchors.leftMargin: 10
        anchors.right: percent.left
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        height: 6
        radius: height / 2
        color: Theme.colors.track

        Rectangle {
            width: parent.width * root.level
            height: parent.height
            radius: parent.radius
            color: root.muted ? Theme.colors.muted : Theme.colors.accent

            Behavior on width {
                MotionAnimation {
                    duration: Theme.motion.fast
                }
            }
        }
    }

    Text {
        id: percent
        anchors.right: parent.right
        anchors.rightMargin: Theme.island.padding
        anchors.verticalCenter: parent.verticalCenter
        width: 30
        horizontalAlignment: Text.AlignRight
        text: root.muted ? "—" : Math.round(root.level * 100)
        color: Theme.colors.text
        font.family: Theme.fonts.mono
        font.pixelSize: Theme.fonts.px(13)
        font.weight: Font.Medium
    }
}
