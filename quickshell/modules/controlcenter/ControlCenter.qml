import QtQuick
import qs.config
import qs.services
import qs.components
import qs.components.icons

// The control center, shown inside the island when it opens all the way:
// header (with a settings button), quick toggles (the Audio tile opens the device page), volume and brightness, the timer, the media card and notifications.
Item {
    id: root

    property bool shown: false
    // "main" (tiles, sliders, media and notifications) or "audio" (device lists).
    property string page: "main"

    signal closeRequested

    readonly property int padding: Theme.controlCenter.padding

    // Grows with the notification list, up to the configured maximum.
    implicitHeight: page === "audio"
        ? Math.min(Theme.controlCenter.maxHeight, 2 * padding + audioPage.implicitHeight)
        : Math.min(Theme.controlCenter.maxHeight, 2 * padding + controls.height + Theme.controlCenter.spacing + notifications.naturalHeight)

    opacity: shown ? 1 : 0
    visible: opacity > 0

    Behavior on opacity {
        MotionAnimation {
            duration: Theme.motion.fast
        }
    }

    // Always reopens on the main page. (Escape is handled by the island for every mode.)
    onShownChanged: {
        if (!shown)
            page = "main";
    }

    Column {
        id: controls
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: root.padding
        spacing: Theme.controlCenter.spacing
        visible: root.page === "main"

        // Header: back arrow and title, and the settings button on the right.
        Item {
            width: parent.width
            height: 32

            Row {
                anchors.verticalCenter: parent.verticalCenter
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

            // Opens the settings panel, which in turn links to the theme and wallpaper panels.
            // The panel replaces the control center (see Island.onPanelChanged).
            IconButton {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                size: 32
                onClicked: Panels.open("settings")
                GearIcon {}
            }
        }

        QuickToggles {
            width: parent.width
            onAudioRequested: root.page = "audio"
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

        TimerCard {
            width: parent.width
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
        visible: root.page === "main"
        anchors.top: controls.bottom
        anchors.topMargin: Theme.controlCenter.spacing
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: root.padding
        anchors.rightMargin: root.padding
        anchors.bottomMargin: root.padding
    }

    AudioPage {
        id: audioPage
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: root.padding
        visible: root.page === "audio"
        onBackRequested: root.page = "main"
    }
}
