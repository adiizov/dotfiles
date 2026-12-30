pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// A timer or a stopwatch, shown in the island's pill while it runs. When a timer ends
// it rings and flashes until clicked. Named Countdown so it doesn't clash with QML's Timer.
//   qs ipc call timer start <minutes>
//   qs ipc call timer stopwatch
//   qs ipc call timer stop
//   qs ipc call timer panel     (the panel with the dial)
Singleton {
    id: root

    // Kept across config reloads.
    property alias running: state.running
    property alias stopwatch: state.stopwatch
    property alias endsAt: state.endsAt       // ms since epoch, timer only
    property alias startedAt: state.startedAt // ms since epoch
    property alias minutes: state.minutes
    property alias preset: state.preset       // minutes the timer panel will start with
    property real now: Date.now()

    readonly property int seconds: !running ? 0 : stopwatch ? Math.floor((now - startedAt) / 1000) : Math.max(0, Math.ceil((endsAt - now) / 1000))
    readonly property real progress: running && !stopwatch && minutes > 0 ? 1 - seconds / (minutes * 60) : 0
    readonly property string label: format(seconds)

    function format(total: int): string {
        const h = Math.floor(total / 3600), m = Math.floor(total % 3600 / 60), s = total % 60;
        const pad = n => String(n).padStart(2, "0");
        return h > 0 ? `${h}:${pad(m)}:${pad(s)}` : `${pad(m)}:${pad(s)}`;
    }

    function start(mins: int) {
        minutes = Math.max(1, mins);
        stopwatch = false;
        now = Date.now();
        startedAt = now;
        endsAt = now + minutes * 60000;
        running = true;
    }

    function startStopwatch() {
        stopwatch = true;
        minutes = 0;
        now = Date.now();
        startedAt = now;
        running = true;
    }

    // Adds (or takes off) minutes from a running timer, never below a minute left.
    function extend(mins: int) {
        if (!running || stopwatch)
            return;
        const end = Math.max(Date.now() + 60000, endsAt + mins * 60000);
        minutes = Math.max(1, minutes + Math.round((end - endsAt) / 60000));
        endsAt = end;
    }

    function stop() {
        running = false;
    }

    function ring() {
        running = false;
        Quickshell.execDetached(["pw-play", "/usr/share/sounds/freedesktop/stereo/alarm-clock-elapsed.oga"]);
        Activities.flash({
            kind: "timer",
            icon: "timer",
            title: "Timer done",
            subtitle: `${minutes} min · click to dismiss`,
            critical: true,
            action: () => {}
        });
    }

    PersistentProperties {
        id: state
        reloadableId: "countdown"

        property bool running: false
        property bool stopwatch: false
        property real endsAt: 0
        property real startedAt: 0
        property int minutes: 0
        property int preset: 25
    }

    Timer {
        running: root.running
        interval: 250
        repeat: true
        onTriggered: {
            root.now = Date.now();
            if (!root.stopwatch && root.now >= root.endsAt)
                root.ring();
        }
    }

    IpcHandler {
        target: "timer"

        function start(minutes: int): void {
            root.start(minutes);
        }
        function stopwatch(): void {
            root.startStopwatch();
        }
        function stop(): void {
            root.stop();
        }
        function panel(): void {
            Panels.toggle("timer");
        }
    }
}
