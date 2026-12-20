import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services

// Everything the lock needs: the curtain that smooths the switch to and from the
// desktop, and the lock itself, which covers every monitor while Lock.locked is true.
// The compositor keeps the screen covered until we unlock, even if Quickshell crashes.
Scope {
    Curtain {}

    WlSessionLock {
        locked: Lock.locked

        LockSurface {}
    }
}
