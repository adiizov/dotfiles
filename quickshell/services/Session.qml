pragma Singleton

import QtQuick
import Quickshell

// Session actions for the power menu: lock, suspend, log out, reboot, power off.
Singleton {
    id: root


    // Runs an action by name, as the power menu's tiles refer to them.
    function perform(action: string) {
        switch (action) {
        case "lock":
            return lock();
        case "suspend":
            return suspend();
        case "logOut":
            return logOut();
        case "reboot":
            return reboot();
        case "powerOff":
            return powerOff();
        }
    }

    function lock() {
        Lock.lock();
    }

    function suspend() {
        Quickshell.execDetached(["systemctl", "suspend"]);
    }

    // Same as Super+Shift+Q in hyprland.lua: hyprshutdown closes apps gracefully when it's installed.
    function logOut() {
        Quickshell.execDetached(["sh", "-c", "command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"]);
    }

    function reboot() {
        Quickshell.execDetached(["systemctl", "reboot"]);
    }

    function powerOff() {
        Quickshell.execDetached(["systemctl", "poweroff"]);
    }
}
