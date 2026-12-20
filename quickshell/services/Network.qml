pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Networking

// Connection summary: wired wins over Wi-Fi when both are up.
Singleton {
    readonly property var devices: Networking.devices.values

    readonly property var wiredDevice: devices.find(d => d.type === DeviceType.Wired && d.connected) ?? null
    readonly property var wifiDevice: devices.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var wifiNetwork: wifiDevice?.networks.values.find(n => n.connected) ?? null

    // "wired", "wifi" or "offline"
    readonly property string kind: wiredDevice ? "wired" : wifiNetwork ? "wifi" : "offline"
    readonly property bool online: kind !== "offline"

    // Wi-Fi signal, 0..1. Wired counts as full strength.
    readonly property real strength: kind === "wired" ? 1 : wifiNetwork?.signalStrength ?? 0

    readonly property string label: {
        switch (kind) {
        case "wired":
            return "Ethernet";
        case "wifi":
            return wifiNetwork.name;
        default:
            return "Offline";
        }
    }
}
