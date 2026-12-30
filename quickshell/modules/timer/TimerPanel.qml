import QtQuick
import qs.config
import qs.services
import qs.components

// The timer panel: big digits between − and +, and a round Start/Stop button.
// Idle, − and + (or scroll, or Up/Down) set the minutes, and the presets pick common
// ones; running, they add or take off a minute and a thin line shows what's left.
// Enter starts or stops, Escape closes. Opened from the control center, from the timer
// in the expanded island, or with `qs ipc call timer panel`. Once running, the pill shows
// a small ring with the time.
Item {
    id: root

    property bool shown: false

    signal closeRequested

    readonly property var presets: [5, 10, 25, 60]
    readonly property bool running: Countdown.running

    function nudge(delta: int) {
        if (running)
            Countdown.extend(delta);
        else
            Countdown.preset = Math.max(1, Math.min(180, Countdown.preset + delta));
    }

    function startOrStop() {
        if (running)
            Countdown.stop();
        else
            Countdown.start(Countdown.preset);
    }

    implicitWidth: Theme.timer.width
    implicitHeight: 2 * Theme.timer.padding + column.implicitHeight

    opacity: shown ? 1 : 0
    visible: opacity > 0

    Behavior on opacity {
        MotionAnimation {
            duration: Theme.motion.fast
        }
    }

    onShownChanged: {
        if (shown)
            keys.forceActiveFocus();
    }

    Item {
        id: keys
        focus: true
        Keys.onUpPressed: root.nudge(1)
        Keys.onDownPressed: root.nudge(-1)
        Keys.onReturnPressed: root.startOrStop()
        Keys.onEnterPressed: root.startOrStop()
    }

    Column {
        id: column
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: Theme.timer.padding
        spacing: 14

        PanelHeader {
            width: parent.width
            title: Countdown.running && Countdown.stopwatch ? "Stopwatch" : "Timer"
        }

        // − 25:00 +   (▶)
        Item {
            width: parent.width
            height: 56

            TimerButton {
                id: minus
                anchors.left: parent.left
                anchors.leftMargin: 4
                anchors.verticalCenter: parent.verticalCenter
                glyph: "󰍴"
                enabled: !(root.running && Countdown.stopwatch)
                opacity: enabled ? 1 : 0.3
                onClicked: root.nudge(-1)
            }

            MouseArea {
                anchors.left: minus.right
                anchors.right: plus.left
                anchors.verticalCenter: parent.verticalCenter
                height: parent.height
                onWheel: wheel => root.nudge(wheel.angleDelta.y > 0 ? 1 : -1)

                Text {
                    anchors.centerIn: parent
                    text: root.running ? Countdown.label : Countdown.format(Countdown.preset * 60)
                    color: root.running ? Theme.colors.warning : Theme.colors.text
                    font.family: Theme.fonts.mono
                    font.pixelSize: Theme.fonts.px(38)
                    font.weight: Font.Medium
                }
            }

            TimerButton {
                id: plus
                anchors.right: go.left
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                glyph: "󰐕"
                enabled: minus.enabled
                opacity: minus.opacity
                onClicked: root.nudge(1)
            }

            TimerButton {
                id: go
                anchors.right: parent.right
                anchors.rightMargin: 2
                anchors.verticalCenter: parent.verticalCenter
                width: 48
                height: 48
                filled: true
                glyph: root.running ? "󰓛" : "󰐊"
                onClicked: root.startOrStop()
            }
        }

        // What's left of a running timer.
        Rectangle {
            width: parent.width
            height: 4
            radius: 2
            color: Theme.colors.track
            visible: root.running && !Countdown.stopwatch

            Rectangle {
                width: parent.width * (1 - Countdown.progress)
                height: parent.height
                radius: parent.radius
                color: Theme.colors.warning

                Behavior on width {
                    NumberAnimation {
                        duration: 250
                    }
                }
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 6
            visible: !root.running

            Repeater {
                model: root.presets

                TextButton {
                    required property int modelData
                    text: modelData + " min"
                    primary: Countdown.preset === modelData
                    onClicked: Countdown.preset = modelData
                }
            }

            TextButton {
                text: "Stopwatch"
                onClicked: Countdown.startStopwatch()
            }
        }
    }
}
