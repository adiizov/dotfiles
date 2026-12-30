//@ pragma UseQApplication

import QtQuick
import Quickshell
import qs.services
import qs.modules.island
import qs.modules.lock
import qs.modules.wallpaper

// Entry point. Each module is created once per screen.
ShellRoot {
    Variants {
        model: Quickshell.screens

        IslandWindow {}
    }

    Background {}
    LockScreen {}

    // Services nothing on screen reads until they have news, created up front so their
    // IPC targets and Hyprland events work from the start.
    Component.onCompleted: [Keyboard, Privacy, Screenshot, Countdown, BluetoothStatus]
}
