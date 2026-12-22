import QtQuick
import qs.config
import qs.services
import qs.components

// Shown in place of the player when nothing is playing: just the Arch logo on a tile the
// size of the cover art, so the island keeps its shape with or without music. Clicking it
// opens the power menu (like Super+Escape). A small dot on its corner marks waiting
// notifications.
Item {
    id: root

    implicitHeight: tile.height

    MouseArea {
        id: tile
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: 52
        height: 52
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        // Like Super+Escape: on the focused monitor.
        onClicked: Panels.open("power")

        SmoothRectangle {
            anchors.fill: parent
            radius: 14
            color: tile.containsMouse ? Theme.colors.surfaceHover : Theme.colors.surface
            scale: tile.pressed ? 0.94 : 1

            Behavior on color {
                ColorAnimation {
                    duration: Theme.motion.fast
                }
            }

            Behavior on scale {
                MotionAnimation {
                    duration: Theme.motion.fast
                }
            }
        }

        Text {
            anchors.centerIn: parent
            text: "" // Arch logo (Nerd Font)
            color: Theme.colors.accent
            font.family: Theme.fonts.mono
            font.pixelSize: 28
        }
    }

    Rectangle {
        x: tile.x + tile.width - width / 2 - 4
        y: tile.y - height / 2 + 4
        width: 9
        height: 9
        radius: width / 2
        visible: Notifications.count > 0 && !Notifications.peace
        color: Theme.colors.accent
        border.width: 2
        border.color: Theme.colors.island
    }
}
