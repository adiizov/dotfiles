import QtQuick
import qs.config
import qs.components
import qs.services

// One wallpaper in the picker: its picture cut to a rounded tile, with a small play
// badge on videos. The current wallpaper is ringed in the accent color; the keyboard
// selection and the pointer lift the tile slightly.
MouseArea {
    id: root

    // Full path of the image or video.
    required property string path
    property bool selected: false

    readonly property bool isVideo: Wallpaper.isVideoFile(path)
    readonly property bool current: path === Wallpaper.path
    // Videos show their cached frame; until it exists the tile stays a plain surface.
    readonly property string picture: isVideo ? (Wallpaper.framePaths[path] ?? "") : path

    implicitWidth: Theme.picker.tileWidth
    implicitHeight: Theme.picker.tileHeight
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    Component.onCompleted: {
        if (isVideo)
            Wallpaper.requestFrame(path);
    }

    Item {
        anchors.fill: parent
        scale: root.pressed ? 0.96 : root.selected || root.containsMouse ? 1.04 : 1

        Behavior on scale {
            MotionAnimation {
                duration: Theme.motion.fast
            }
        }

        SmoothClippingRectangle {
            anchors.fill: parent
            radius: Theme.picker.tileRadius
            color: Theme.colors.surface

            Image {
                anchors.fill: parent
                source: root.picture === "" ? "" : "file://" + root.picture.split("/").map(encodeURIComponent).join("/")
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                // Small decode: a tile is tiny, the files are screen-sized.
                sourceSize.width: Theme.picker.tileWidth * 2
                sourceSize.height: Theme.picker.tileHeight * 2
                opacity: status === Image.Ready ? 1 : 0

                Behavior on opacity {
                    MotionAnimation {
                        duration: Theme.motion.fast
                    }
                }
            }

            // Play badge on videos.
            Rectangle {
                visible: root.isVideo
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                anchors.margins: 6
                width: 22
                height: 22
                radius: width / 2
                color: Qt.alpha(Theme.colors.island, 0.7)

                Text {
                    anchors.centerIn: parent
                    anchors.horizontalCenterOffset: 1
                    text: "▶"
                    color: Theme.colors.text
                    font.pixelSize: 10
                }
            }
        }

        // Ring around the current wallpaper (or a fainter one around the selection).
        SmoothRectangle {
            anchors.fill: parent
            anchors.margins: -3
            radius: Theme.picker.tileRadius + 3
            color: "transparent"
            borderWidth: 2
            borderColor: root.current ? Theme.colors.accent : Theme.colors.border
            opacity: root.current || root.selected ? 1 : 0

            Behavior on opacity {
                MotionAnimation {
                    duration: Theme.motion.fast
                }
            }
        }
    }
}
