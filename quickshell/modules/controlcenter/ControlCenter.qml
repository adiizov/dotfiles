import QtQuick
import qs.config
import qs.services
import qs.components
import qs.components.icons

// The control center, shown inside the island when it opens all the way:
// header, quick toggles, volume and brightness, the media card and notifications.
Item {
    id: root

    property bool shown: false

    signal closeRequested

    readonly property int padding: Theme.controlCenter.padding

    // Grows with the notification list, up to the configured maximum.
    implicitHeight: Math.min(Theme.controlCenter.maxHeight, 2 * padding + controls.height + Theme.controlCenter.spacing + notifications.naturalHeight)

    opacity: shown ? 1 : 0
    visible: opacity > 0

    Behavior on opacity {
        MotionAnimation {
            duration: Theme.motion.fast
        }
    }

    Column {
        id: controls
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: root.padding
        spacing: Theme.controlCenter.spacing

        // Header: back arrow and title.
        Row {
            spacing: 10

            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                size: 32
                onClicked: root.closeRequested()
                ArrowIcon {}
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Control Center"
                color: Theme.colors.text
                font.family: Theme.fonts.sans
                font.pixelSize: Theme.fonts.px(17)
                font.weight: Font.Medium
            }
        }

        QuickToggles {
            width: parent.width
        }

        SliderBar {
            width: parent.width
            value: Audio.muted ? 0 : Audio.volume
            onMoved: value => Audio.setVolume(value)

            SpeakerIcon {
                volume: Audio.volume
                muted: Audio.muted
                color: Theme.colors.accentText
            }
        }

        SliderBar {
            width: parent.width
            available: Brightness.available
            value: Brightness.value
            onMoved: value => Brightness.set(value)

            SunIcon {
                level: Brightness.value
                color: Theme.colors.accentText
            }
        }

        MediaCard {
            width: parent.width
            visible: Media.hasPlayer
        }

        // Divider between the controls and the notifications.
        Rectangle {
            width: parent.width
            height: 1
            color: Theme.colors.border
        }
    }

    NotificationList {
        id: notifications
        anchors.top: controls.bottom
        anchors.topMargin: Theme.controlCenter.spacing
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: root.padding
        anchors.rightMargin: root.padding
        anchors.bottomMargin: root.padding
    }
}
