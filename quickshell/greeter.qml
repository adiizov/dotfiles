//@ pragma UseQApplication

import QtQuick
import Quickshell
import qs.config
import qs.modules.greeter

// Entry point for the login screen, separate from shell.qml (the desktop).
// greetd runs it at boot inside the cage compositor, which shows this one window
// full screen:  cage -s -- qs -p /etc/greetd/quickshell/greeter.qml
// See greeter/install.sh for how it gets there.
ShellRoot {
    FloatingWindow {
        color: Theme.colors.island

        Greeter {
            anchors.fill: parent
        }
    }
}
