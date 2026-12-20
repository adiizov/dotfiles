pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// External monitor brightness over DDC/CI, via ddcutil.
// If ddcutil is missing or the monitor doesn't answer, `available` stays false.
Singleton {
    id: root

    property bool available: false
    property real value: 0 // 0..1

    // DDC is slow, so writes are coalesced: only the last value in a burst is sent.
    function set(newValue: real) {
        value = Math.max(0, Math.min(1, newValue));
        writeDelay.restart();
    }

    // VCP feature 0x10 is brightness. Brief output looks like: "VCP 10 C 50 100".
    Process {
        running: true
        command: ["ddcutil", "--brief", "getvcp", "10"]
        stdout: StdioCollector {
            onStreamFinished: {
                const fields = text.trim().split(/\s+/);
                const current = Number(fields[3]);
                const max = Number(fields[4]);
                if (fields[0] === "VCP" && max > 0) {
                    root.value = current / max;
                    root.available = true;
                }
            }
        }
    }

    Timer {
        id: writeDelay
        interval: 250
        onTriggered: writer.exec(["ddcutil", "--noverify", "setvcp", "10", String(Math.round(root.value * 100))])
    }

    Process {
        id: writer
    }
}
