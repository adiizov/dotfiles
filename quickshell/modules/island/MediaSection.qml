import QtQuick
import qs.config
import qs.services
import qs.components
import qs.components.icons

// Now playing, in the expanded island: cover art, title and artist, and a thin progress
// line. Pointing at it swaps the title for the playback controls in the same spot, so
// nothing moves or squeezes; the cover itself plays and pauses on a click.
// While paused the cover dims under a play mark and the artist line says so.
Item {
    id: root

    readonly property bool showControls: hover.hovered

    implicitHeight: art.height

    HoverHandler {
        id: hover
    }

    // --- Cover ---

    MouseArea {
        id: art
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: 52
        height: 52
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Media.togglePlaying()

        SmoothClippingRectangle {
            anchors.fill: parent
            radius: 14
            color: Theme.colors.surface
            scale: art.pressed ? 0.94 : 1

            Behavior on scale {
                MotionAnimation {
                    duration: Theme.motion.fast
                }
            }

            Image {
                anchors.fill: parent
                source: Media.artUrl
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                sourceSize: Qt.size(width * 2, height * 2)
            }

            // A scrim with the play/pause mark: always while paused, on hover while playing.
            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, 0.45)
                opacity: !Media.isPlaying || art.containsMouse ? 1 : 0

                Behavior on opacity {
                    MotionAnimation {
                        duration: Theme.motion.fast
                    }
                }

                PlayPauseIcon {
                    anchors.centerIn: parent
                    playing: Media.isPlaying
                    color: "white"
                }
            }
        }
    }

    // --- Title and artist, or the controls in their place ---

    Item {
        id: info
        anchors.left: art.right
        anchors.leftMargin: 12
        anchors.right: parent.right
        anchors.top: art.top
        anchors.bottom: progressTrack.top
        anchors.bottomMargin: 4

        Column {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            opacity: root.showControls ? 0 : 1
            visible: opacity > 0

            Behavior on opacity {
                MotionAnimation {
                    duration: Theme.motion.fast
                }
            }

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
                text: Media.isPlaying ? Media.artist : (Media.artist !== "" ? `Paused · ${Media.artist}` : "Paused")
                visible: text !== ""
                elide: Text.ElideRight
                color: Theme.colors.subtext
                font.family: Theme.fonts.sans
                font.pixelSize: Theme.fonts.px(11)
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6
            opacity: root.showControls ? 1 : 0
            visible: opacity > 0

            Behavior on opacity {
                MotionAnimation {
                    duration: Theme.motion.fast
                }
            }

            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                onClicked: Media.previous()
                SkipIcon {
                    backward: true
                }
            }

            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                size: 32
                onClicked: Media.togglePlaying()
                PlayPauseIcon {
                    playing: Media.isPlaying
                }
            }

            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                onClicked: Media.next()
                SkipIcon {}
            }
        }
    }

    // --- Progress ---

    // Thin and quiet; hidden when the player doesn't report a length.
    Rectangle {
        id: progressTrack
        anchors.left: info.left
        anchors.right: parent.right
        anchors.bottom: art.bottom
        anchors.bottomMargin: 3
        height: 3
        radius: height / 2
        color: Theme.colors.track
        opacity: Media.progress > 0 ? 1 : 0

        Rectangle {
            width: parent.width * Math.min(1, Media.progress)
            height: parent.height
            radius: parent.radius
            color: Media.isPlaying ? Theme.colors.accent : Theme.colors.subtext

            Behavior on width {
                NumberAnimation {
                    duration: 1000
                    easing.type: Easing.Linear
                }
            }
        }
    }
}
