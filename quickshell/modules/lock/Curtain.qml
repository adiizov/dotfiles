import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services

// A full-screen cover that looks exactly like the lock screen's background (LockBackground).
// It fades in over the desktop before locking and fades out after unlocking,
// so the switch to and from the lock screen is smooth (see services/Lock.qml).
// It never takes clicks or keys.
Variants {
    model: Quickshell.screens

    PanelWindow {
        required property ShellScreen modelData

        screen: modelData
        // Stays on the screen (see-through) for the whole time the session is locked.
        // Hyprland fades newly shown layers in; if the curtain only appeared at unlock it
        // would still be half-transparent when the lock goes, and the desktop would flash.
        visible: Lock.locked || Lock.curtainOpacity > 0
        color: "transparent"

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "quickshell-curtain"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        exclusionMode: ExclusionMode.Ignore
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        // Empty input region: clicks go to whatever is underneath.
        mask: Region {}

        LockBackground {
            anchors.fill: parent
            opacity: Lock.curtainOpacity
        }
    }
}
