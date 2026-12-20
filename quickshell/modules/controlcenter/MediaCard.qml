import QtQuick
import QtQuick.Effects
import qs.config
import qs.services
import qs.components
import qs.components.icons

// Now-playing card: blurred cover art as the background, track info,
// a big play/pause button and a progress line between previous and next.
SmoothClippingRectangle {
    id: root

    implicitHeight: 128
    radius: 20
    color: Theme.colors.surface

    // Background: the cover, blurred and darkened so text stays readable.
    Image {
        id: cover
        anchors.fill: parent
        source: Media.artUrl
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: false
    }

    MultiEffect {
        anchors.fill: parent
        source: cover
        visible: cover.status === Image.Ready
        blurEnabled: true
        blur: 1
        blurMax: 48
        brightness: -0.25
        saturation: 0.2
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Qt.alpha(Theme.colors.island, 0.85) }
            GradientStop { position: 1; color: Qt.alpha(Theme.colors.island, 0.2) }
        }
    }

    Item {
        anchors.fill: parent
        anchors.margins: 16

        Row {
            id: device
            anchors.top: parent.top
            spacing: 6

            SpeakerIcon {
                anchors.verticalCenter: parent.verticalCenter
                width: 12
                height: 10
                color: Theme.colors.subtext
            }

            Text {
                text: Audio.sinkName
                color: Theme.colors.subtext
                font.family: Theme.fonts.sans
                font.pixelSize: Theme.fonts.px(11)
            }
        }

        Column {
            anchors.left: parent.left
            anchors.right: playButton.left
            anchors.rightMargin: 12
            anchors.verticalCenter: playButton.verticalCenter

            Text {
                width: parent.width
                text: Media.title
                elide: Text.ElideRight
                color: Theme.colors.text
                font.family: Theme.fonts.sans
                font.pixelSize: Theme.fonts.px(17)
                font.weight: Font.Medium
            }

            Text {
                width: parent.width
                text: Media.artist
                visible: text !== ""
                elide: Text.ElideRight
                color: Theme.colors.subtext
                font.family: Theme.fonts.sans
                font.pixelSize: Theme.fonts.px(12)
            }
        }

        // Big white play/pause button.
        MouseArea {
            id: playButton
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -6
            width: 44
            height: 44
            enabled: Media.hasPlayer
            cursorShape: Qt.PointingHandCursor
            onClicked: Media.togglePlaying()

            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: Theme.colors.text
                scale: playButton.pressed ? 0.92 : 1

                Behavior on scale {
                    MotionAnimation {
                        duration: Theme.motion.fast
                    }
                }
            }

            PlayPauseIcon {
                anchors.centerIn: parent
                playing: Media.isPlaying
                color: Theme.colors.island
            }
        }

        Row {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            spacing: 10

            IconButton {
                id: previous
                anchors.verticalCenter: parent.verticalCenter
                size: 24
                onClicked: Media.previous()
                SkipIcon {
                    width: 10
                    height: 10
                    backward: true
                }
            }

            // Progress line.
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - previous.width - next.width - 2 * parent.spacing
                height: 4
                radius: height / 2
                color: Qt.alpha(Theme.colors.text, 0.2)

                Rectangle {
                    width: parent.width * Media.progress
                    height: parent.height
                    radius: height / 2
                    color: Theme.colors.text

                    Behavior on width {
                        MotionAnimation {}
                    }
                }
            }

            IconButton {
                id: next
                anchors.verticalCenter: parent.verticalCenter
                size: 24
                onClicked: Media.next()
                SkipIcon {
                    width: 10
                    height: 10
                }
            }
        }
    }
}
