import QtQuick
import qs.config
import qs.services
import qs.components

// Timer row in the control center: what the timer is doing, and a click opens the timer
// panel with the dial (it replaces the control center, like the other panels).
MouseArea {
    id: root

    implicitHeight: 48
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: Panels.open("timer")

    SmoothRectangle {
        anchors.fill: parent
        radius: 16
        color: root.containsMouse ? Theme.colors.surfaceHover : Theme.colors.surface
    }

    ProgressRing {
        id: ring
        anchors.left: parent.left
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        width: 26
        height: 26
        lineWidth: 3
        color: Theme.colors.warning
        value: !Countdown.running ? 0 : Countdown.stopwatch ? (Countdown.seconds % 60) / 60 : 1 - Countdown.progress
    }

    Text {
        anchors.left: ring.right
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        text: "Timer"
        color: Theme.colors.text
        font.family: Theme.fonts.sans
        font.pixelSize: Theme.fonts.px(14)
        font.weight: Font.Medium
    }

    Text {
        anchors.right: chevron.left
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        text: !Countdown.running ? "Off" : Countdown.stopwatch ? `Stopwatch · ${Countdown.label}` : `${Countdown.label} left`
        color: Countdown.running ? Theme.colors.warning : Theme.colors.subtext
        font.family: Theme.fonts.mono
        font.pixelSize: Theme.fonts.px(13)
    }

    Text {
        id: chevron
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        text: "›"
        color: Theme.colors.subtext
        font.pixelSize: 20
    }
}
