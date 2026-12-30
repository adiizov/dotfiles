import QtQuick
import qs.config
import qs.services
import qs.components

// The timer panel: a dial and Start. Idle, the ring shows the minutes set (a full ring is
// an hour); scroll on it or press Up/Down to change them, or pick a preset. Running, it
// shows the time left (a stopwatch sweeps once a minute) and Start becomes Stop.
// Enter starts or stops, Escape closes. Opened from the control center, from the timer
// in the expanded island, or with `qs ipc call timer panel`.
Item {
    id: root

    property bool shown: false

    signal closeRequested

    readonly property var presets: [5, 10, 25, 60]
    readonly property bool running: Countdown.running

    function nudge(delta: int) {
        if (!running)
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
            title: "Timer"
        }

        // --- Dial ---

        MouseArea {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Theme.timer.dial
            height: Theme.timer.dial
            onWheel: wheel => root.nudge(wheel.angleDelta.y > 0 ? 1 : -1)

            ProgressRing {
                anchors.fill: parent
                lineWidth: 8
                color: Theme.colors.warning
                value: {
                    if (!root.running)
                        return Math.min(1, Countdown.preset / 60);
                    if (Countdown.stopwatch)
                        return (Countdown.seconds % 60) / 60;
                    return 1 - Countdown.progress;
                }

                Behavior on value {
                    enabled: !root.running
                    MotionAnimation {
                        duration: Theme.motion.fast
                    }
                }
            }

            Column {
                anchors.centerIn: parent
                spacing: 2

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.running ? Countdown.label : Countdown.format(Countdown.preset * 60)
                    color: Theme.colors.text
                    font.family: Theme.fonts.mono
                    font.pixelSize: Theme.fonts.px(32)
                    font.weight: Font.Medium
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: !root.running ? "scroll to set" : Countdown.stopwatch ? "stopwatch" : `of ${Countdown.minutes} min`
                    color: Theme.colors.subtext
                    font.family: Theme.fonts.sans
                    font.pixelSize: Theme.fonts.px(11)
                }
            }
        }

        // --- Presets ---

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 6
            opacity: root.running ? 0.4 : 1
            enabled: !root.running

            Repeater {
                model: root.presets

                TextButton {
                    required property int modelData
                    text: modelData
                    primary: Countdown.preset === modelData
                    onClicked: Countdown.preset = modelData
                }
            }

            TextButton {
                text: "Stopwatch"
                onClicked: Countdown.startStopwatch()
            }
        }

        TextButton {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 140
            height: 36
            primary: true
            text: root.running ? "Stop" : "Start"
            onClicked: root.startOrStop()
        }
    }
}
