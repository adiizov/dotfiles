//@ pragma UseQApplication

import QtQuick
import Quickshell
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
}
