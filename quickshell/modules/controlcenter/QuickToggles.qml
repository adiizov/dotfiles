import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components
import qs.components.icons

// The tile grid: network, audio output and dark mode on top; Bluetooth, Peace and Night
// Light below.
GridLayout {
    id: root

    // The audio tile opens the device page instead of switching on its own.
    signal audioRequested

    columns: 3
    rowSpacing: Theme.controlCenter.spacing
    columnSpacing: Theme.controlCenter.spacing

    ToggleTile {
        id: network
        Layout.fillWidth: true
        title: Network.kind === "wired" ? "Ethernet" : "Wi-Fi"
        subtitle: Network.label
        active: Network.online

        EthernetIcon {
            visible: Network.kind === "wired"
            color: network.foreground
        }

        WifiIcon {
            visible: Network.kind !== "wired"
            strength: Network.strength
            color: network.foreground
            dimColor: Qt.alpha(network.foreground, 0.3)
        }
    }

    ToggleTile {
        id: audio
        Layout.fillWidth: true
        title: "Audio"
        subtitle: Audio.sinkName
        active: !Audio.muted
        onClicked: root.audioRequested()

        SpeakerIcon {
            volume: Audio.volume
            muted: Audio.muted
            color: audio.foreground
        }
    }

    ToggleTile {
        id: darkMode
        Layout.fillWidth: true
        title: "Dark mode"
        subtitle: active ? "On" : "Off"
        active: !ColorScheme.isLight
        onClicked: ColorScheme.toggleAppearance()

        ContrastIcon {
            color: darkMode.foreground
        }
    }

    ToggleTile {
        id: bluetooth
        Layout.fillWidth: true
        title: "Bluetooth"
        subtitle: BluetoothStatus.label
        available: BluetoothStatus.available
        active: BluetoothStatus.enabled
        onClicked: BluetoothStatus.toggle()

        BluetoothIcon {
            color: bluetooth.foreground
        }
    }

    ToggleTile {
        id: peace
        Layout.fillWidth: true
        title: "Peace"
        subtitle: Notifications.peace ? "On" : "Off"
        active: Notifications.peace
        onClicked: Notifications.peace = !Notifications.peace

        PeaceIcon {
            color: peace.foreground
        }
    }

    ToggleTile {
        id: nightLight
        Layout.fillWidth: true
        title: "Night Light"
        subtitle: NightLight.available ? (NightLight.enabled ? "On" : "Off") : "Unavailable"
        available: NightLight.available
        active: NightLight.enabled
        onClicked: NightLight.toggle()

        MoonIcon {
            color: nightLight.foreground
        }
    }
}
