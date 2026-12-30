pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Bluetooth

// Power state of the default Bluetooth adapter, if there is one.
// Named BluetoothStatus so it doesn't clash with Quickshell's own `Bluetooth` type.
// A device connecting or disconnecting flashes on the island (with its battery, when it
// reports one).
Singleton {
    id: root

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

    // Addresses connected last time we looked; null until the first look, so devices
    // already connected at startup don't flash.
    property var seen: null

    onConnectedDevicesChanged: {
        const now = connectedDevices.map(d => d.address);
        if (seen !== null) {
            for (const d of connectedDevices)
                if (!seen.includes(d.address))
                    announce(d, true);
            for (const d of Bluetooth.devices.values)
                if (seen.includes(d.address) && !now.includes(d.address))
                    announce(d, false);
        }
        seen = now;
    }

    function announce(device: var, connected: bool) {
        const battery = connected && device.batteryAvailable ? ` · ${Math.round(device.battery * 100)}%` : "";
        Activities.flash({
            kind: "bluetooth",
            icon: "bluetooth",
            title: device.name || device.deviceName || "Bluetooth device",
            subtitle: (connected ? "Connected" : "Disconnected") + battery
        });
    }

    function toggle() {
        if (adapter)
            adapter.enabled = !adapter.enabled;
    }
}
