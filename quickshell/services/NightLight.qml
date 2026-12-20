pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Warm screen tint, done by keeping hyprsunset running while enabled.
// Stopping hyprsunset restores normal colors.
Singleton {
    id: root

    readonly property int temperature: 4500 // Kelvin; lower is warmer
    readonly property bool available: probe.found

    property alias enabled: state.enabled

    function toggle() {
        enabled = !enabled;
    }

    PersistentProperties {
        id: state
        reloadableId: "nightLight"

        property bool enabled: false
    }

    Process {
        running: root.available && root.enabled
        command: ["hyprsunset", "--temperature", String(root.temperature)]
    }

    // Checks once whether hyprsunset is installed.
    Process {
        id: probe

        property bool found: false

        running: true
        command: ["sh", "-c", "command -v hyprsunset"]
        onExited: code => found = code === 0
    }
}
