import QtQuick
import qs.config
import qs.services
import qs.components

// The running timer, as the expanded island's left slot: a ring with the time left (or
// gone by) and what it is. Clicking opens the timer panel.
MouseArea {
    id: root

    implicitHeight: 52
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: Panels.open("timer")

    ProgressRing {
        id: ring
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: 52
        height: 52
        lineWidth: 4
        value: Countdown.stopwatch ? (Countdown.seconds % 60) / 60 : 1 - Countdown.progress
        color: Theme.colors.warning
        scale: root.pressed ? 0.94 : 1

        Text {
            anchors.centerIn: parent
            text: "󰔛"
            color: Theme.colors.warning
            font.family: Theme.fonts.mono
            font.pixelSize: 18
        }
    }

    Column {
        anchors.left: ring.right
        anchors.leftMargin: 12
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1

        Text {
            text: Countdown.label
            color: Theme.colors.text
            font.family: Theme.fonts.mono
            font.pixelSize: Theme.fonts.px(17)
            font.weight: Font.Medium
        }

        Text {
            width: parent.width
            elide: Text.ElideRight
            text: Countdown.stopwatch ? "Stopwatch" : `Timer · ${Countdown.minutes} min`
            color: Theme.colors.subtext
            font.family: Theme.fonts.sans
            font.pixelSize: Theme.fonts.px(11)
        }
    }
}
