import QtQuick
import qs.config
import qs.services
import qs.components

// Timer row in the control center: presets and a stopwatch; while one runs, the time
// left (or gone by), a thin progress line and Stop. The island's pill shows it too.
SmoothClippingRectangle {
    id: root

    readonly property var presets: [5, 10, 25, 60]

    implicitHeight: 48
    radius: 16
    color: Theme.colors.surface

    // Progress of a running timer, filling from the left.
    Rectangle {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: parent.width * Countdown.progress
        visible: Countdown.running && !Countdown.stopwatch
        color: Theme.colors.warning
        opacity: 0.16

        Behavior on width {
            NumberAnimation {
                duration: 250
            }
        }
    }

    Text {
        id: icon
        anchors.left: parent.left
        anchors.leftMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        text: "󰔛"
        color: Theme.colors.warning
        font.family: Theme.fonts.mono
        font.pixelSize: 18
    }

    // Idle: the presets.
    Row {
        anchors.left: icon.right
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6
        visible: !Countdown.running

        Repeater {
            model: root.presets

            TextButton {
                required property int modelData
                text: modelData + " min"
                onClicked: Countdown.start(modelData)
            }
        }

        TextButton {
            text: "Stopwatch"
            onClicked: Countdown.startStopwatch()
        }
    }

    // Running: the time and Stop.
    Text {
        anchors.left: icon.right
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        visible: Countdown.running
        text: Countdown.stopwatch ? `Stopwatch · ${Countdown.label}` : `${Countdown.label} left of ${Countdown.minutes} min`
        color: Theme.colors.text
        font.family: Theme.fonts.mono
        font.pixelSize: Theme.fonts.px(13)
        font.weight: Font.Medium
    }

    TextButton {
        anchors.right: parent.right
        anchors.rightMargin: 9
        anchors.verticalCenter: parent.verticalCenter
        visible: Countdown.running
        text: "Stop"
        onClicked: Countdown.stop()
    }
}
