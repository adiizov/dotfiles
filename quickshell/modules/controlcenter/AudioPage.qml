import QtQuick
import Quickshell.Services.Pipewire
import qs.config
import qs.services
import qs.components
import qs.components.icons

// The control center's audio page, opened from the Audio tile: pick the output and
// input device, and set each one's volume.
Column {
    id: root

    signal backRequested

    spacing: Theme.controlCenter.spacing

    // Header: back arrow and title.
    Row {
        spacing: 10

        IconButton {
            anchors.verticalCenter: parent.verticalCenter
            size: 32
            onClicked: root.backRequested()
            ArrowIcon {}
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "Audio"
            color: Theme.colors.text
            font.family: Theme.fonts.sans
            font.pixelSize: Theme.fonts.px(17)
            font.weight: Font.Medium
        }
    }

    SectionLabel {
        text: "Output"
    }

    Repeater {
        model: Audio.sinks

        DeviceRow {
            required property PwNode modelData
            label: Audio.deviceName(modelData)
            selected: modelData === Audio.sink
            onClicked: Audio.setSink(modelData)
        }
    }

    SliderBar {
        width: parent.width
        available: Audio.sink !== null
        value: Audio.muted ? 0 : Audio.volume
        onMoved: value => Audio.setVolume(value)

        SpeakerIcon {
            volume: Audio.volume
            muted: Audio.muted
            color: Theme.colors.accentText
        }
    }

    SectionLabel {
        text: "Input"
    }

    Repeater {
        model: Audio.sources

        DeviceRow {
            required property PwNode modelData
            label: Audio.deviceName(modelData)
            selected: modelData === Audio.source
            onClicked: Audio.setSource(modelData)
        }
    }

    Text {
        visible: Audio.sources.length === 0
        text: "No input devices"
        color: Theme.colors.subtext
        font.family: Theme.fonts.sans
        font.pixelSize: Theme.fonts.px(13)
    }

    SliderBar {
        width: parent.width
        visible: Audio.source !== null
        value: Audio.sourceMuted ? 0 : Audio.sourceVolume
        onMoved: value => Audio.setSourceVolume(value)

        MicIcon {
            muted: Audio.sourceMuted
            color: Theme.colors.accentText
        }
    }

    component SectionLabel: Text {
        leftPadding: 4
        topPadding: 4
        color: Theme.colors.subtext
        font.family: Theme.fonts.sans
        font.pixelSize: Theme.fonts.px(12)
        font.weight: Font.Medium
    }

    // One device: a radio dot and its name. The chosen one is filled with the accent.
    component DeviceRow: MouseArea {
        id: row

        property string label
        property bool selected: false

        width: parent.width
        height: 44
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        SmoothRectangle {
            anchors.fill: parent
            radius: 14
            color: row.selected ? Theme.colors.accent : row.containsMouse ? Theme.colors.surfaceHover : Theme.colors.surface

            Behavior on color {
                ColorAnimation {
                    duration: Theme.motion.fast
                }
            }
        }

        Rectangle {
            id: dot
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            width: 16
            height: 16
            radius: 8
            color: "transparent"
            border.width: 1.6
            border.color: row.selected ? Theme.colors.accentText : Theme.colors.subtext

            Rectangle {
                anchors.centerIn: parent
                width: 8
                height: 8
                radius: 4
                visible: row.selected
                color: Theme.colors.accentText
            }
        }

        Text {
            anchors.left: dot.right
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            text: row.label
            elide: Text.ElideRight
            color: row.selected ? Theme.colors.accentText : Theme.colors.text
            font.family: Theme.fonts.sans
            font.pixelSize: Theme.fonts.px(13)
        }
    }
}
