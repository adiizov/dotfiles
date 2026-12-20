import QtQuick
import qs.config
import qs.services
import qs.components
import qs.components.icons

// An outlined pill with network and volume.
// Click it to open the control center; scroll over it to change the volume.
MouseArea {
    id: root

    readonly property real volumeStep: 0.05

    implicitWidth: content.implicitWidth + 2 * 12
    implicitHeight: 32
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    onWheel: wheel => Audio.changeVolume(wheel.angleDelta.y > 0 ? volumeStep : -volumeStep)

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.containsMouse ? Theme.colors.surfaceHover : Theme.colors.surface
        border.width: 1
        border.color: Theme.colors.border

        Behavior on color {
            ColorAnimation {
                duration: Theme.motion.fast
            }
        }
    }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: 12

        Item {
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: Network.kind === "wired" ? ethernet.implicitWidth : wifi.implicitWidth
            implicitHeight: 14

            EthernetIcon {
                id: ethernet
                anchors.centerIn: parent
                visible: Network.kind === "wired"
                color: Theme.colors.accent
            }

            WifiIcon {
                id: wifi
                anchors.centerIn: parent
                visible: Network.kind !== "wired"
                strength: Network.strength
                color: Theme.colors.accent
            }
        }

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            SpeakerIcon {
                anchors.verticalCenter: parent.verticalCenter
                volume: Audio.volume
                muted: Audio.muted
                color: Audio.muted ? Theme.colors.subtext : Theme.colors.accent
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Math.round(Audio.volume * 100)
                color: Audio.muted ? Theme.colors.subtext : Theme.colors.text
                font.family: Theme.fonts.mono
                font.pixelSize: Theme.fonts.px(12)
            }
        }
    }
}
