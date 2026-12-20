import QtQuick
import qs.config
import qs.services
import qs.components
import qs.components.icons

// Cover art and track info for the current player.
// Playback controls fade in only while the pointer is over this section,
// so at a glance it stays as clean as a now-playing card.
Item {
    id: root

    readonly property bool showControls: Media.hasPlayer && hover.hovered

    implicitHeight: art.height

    HoverHandler {
        id: hover
    }

    SmoothClippingRectangle {
        id: art
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: 48
        height: 48
        radius: 12
        color: Theme.colors.surface

        Image {
            anchors.fill: parent
            source: Media.artUrl
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            sourceSize: Qt.size(width * 2, height * 2)
        }
    }

    Column {
        anchors.left: art.right
        anchors.leftMargin: 10
        anchors.right: root.showControls ? controls.left : parent.right
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Row {
            width: parent.width
            spacing: 7

            EqualizerBars {
                anchors.verticalCenter: parent.verticalCenter
                visible: Media.isPlaying
                active: Media.isPlaying
                barCount: 3
                maxHeight: 11
            }

            Text {
                width: parent.width - (Media.isPlaying ? x : 0)
                text: Media.title
                elide: Text.ElideRight
                color: Theme.colors.text
                font.family: Theme.fonts.sans
                font.pixelSize: Theme.fonts.px(13)
                font.weight: Font.Medium
            }
        }

        Text {
            width: parent.width
            text: Media.artist
            visible: text !== ""
            elide: Text.ElideRight
            color: Theme.colors.subtext
            font.family: Theme.fonts.sans
            font.pixelSize: Theme.fonts.px(11)
        }
    }

    Row {
        id: controls
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        opacity: root.showControls ? 1 : 0
        visible: opacity > 0

        Behavior on opacity {
            MotionAnimation {
                duration: Theme.motion.fast
            }
        }

        IconButton {
            onClicked: Media.previous()
            SkipIcon {
                backward: true
            }
        }

        IconButton {
            size: 32
            onClicked: Media.togglePlaying()
            PlayPauseIcon {
                playing: Media.isPlaying
            }
        }

        IconButton {
            onClicked: Media.next()
            SkipIcon {}
        }
    }
}
