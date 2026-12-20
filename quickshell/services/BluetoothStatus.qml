pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Bluetooth

// Power state of the default Bluetooth adapter, if there is one.
// Named BluetoothStatus so it doesn't clash with Quickshell's own `Bluetooth` type.
Singleton {
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool available: adapter !== null
    readonly property bool enabled: adapter?.enabled ?? false

    readonly property var connectedDevices: Bluetooth.devices.values.filter(d => d.connected)

    readonly property string label: {
        if (!available)
            return "Unavailable";
        if (!enabled)
            return "Off";
        return connectedDevices.length > 0 ? connectedDevices[0].name : "On";
    }

    function toggle() {
        if (adapter)
            adapter.enabled = !adapter.enabled;
    }
}
