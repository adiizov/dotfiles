import QtQuick
import qs.config
import qs.services
import qs.components
import qs.components.icons

// Now playing, in the expanded island: cover art, title and artist, and a thin progress
// line. Pointing at it swaps the title for the playback controls in the same spot, so
// nothing moves or squeezes; the cover itself plays and pauses on a click, and scrolling
// on it skips 5 s back or forth. Click or drag the progress line to seek. With more
// than one player, dots in the corner show which one this is; clicking them switches.
// While paused the cover dims under a play mark and the artist line says so.
// The progress line and the equalizer take their color from the cover.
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
        onWheel: wheel => Media.seekBy(wheel.angleDelta.y > 0 ? 5 : -5)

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
                    color: Media.tint
                }

                Text {
                    width: parent.width - (Media.isPlaying ? x : 0) - (players.visible ? players.width + 6 : 0)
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

    // --- Which player ---

    MouseArea {
        id: players
        anchors.right: parent.right
        anchors.top: art.top
        anchors.topMargin: 2
        visible: Media.withTracks.length > 1 && !root.showControls
        width: dots.implicitWidth + 8
        height: 14
        cursorShape: Qt.PointingHandCursor
        onClicked: Media.cyclePlayer()

        Row {
            id: dots
            anchors.centerIn: parent
            spacing: 3

            Repeater {
                model: Media.withTracks

                Rectangle {
                    required property var modelData
                    width: 5
                    height: 5
                    radius: 2.5
                    color: modelData === Media.player ? Theme.colors.text : Theme.colors.muted
                }
            }
        }
    }

    // --- Progress ---

    // Thin and quiet; hidden when the player doesn't report a length. Grows a little and
    // shows a knob under the pointer when the player can seek.
    Item {
        id: progressTrack
        anchors.left: info.left
        anchors.right: parent.right
        anchors.bottom: art.bottom
        anchors.bottomMargin: 3
        height: 3
        opacity: Media.progress > 0 ? 1 : 0

        readonly property bool active: seekArea.containsMouse || seekArea.pressed
        // While dragging, the line follows the pointer instead of the player.
        readonly property real shown: seekArea.pressed ? seekArea.fraction : Math.min(1, Media.progress)

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: progressTrack.active ? 5 : 3
            radius: height / 2
            color: Theme.colors.track

            Behavior on height {
                MotionAnimation {
                    duration: Theme.motion.fast
                }
            }

            Rectangle {
                width: parent.width * progressTrack.shown
                height: parent.height
                radius: parent.radius
                color: Media.isPlaying ? Media.tint : Theme.colors.subtext

                Behavior on width {
                    enabled: !seekArea.pressed
                    NumberAnimation {
                        duration: 1000
                        easing.type: Easing.Linear
                    }
                }
            }
        }

        Rectangle {
            visible: progressTrack.active && Media.canSeek
            x: parent.width * progressTrack.shown - width / 2
            anchors.verticalCenter: parent.verticalCenter
            width: 11
            height: 11
            radius: 5.5
            color: Theme.colors.text
        }

        MouseArea {
            id: seekArea
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            height: 14
            enabled: Media.canSeek
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor

            property real fraction: 0
            function follow(x: real) {
                fraction = Math.max(0, Math.min(1, x / width));
            }
            onPressed: mouse => follow(mouse.x)
            onPositionChanged: mouse => {
                if (pressed)
                    follow(mouse.x);
            }
            onReleased: Media.seek(fraction)
        }
    }
}
