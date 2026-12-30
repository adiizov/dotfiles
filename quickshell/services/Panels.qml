pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// Which full panel the island is showing, if any: "launcher", "power", "wallpaper", "theme",
// "settings", "calendar", "timer", "screenshot" or "". Only one is open at a time; opening one replaces the other.
// Closing always closes completely (Escape, or a click outside the island), back to
// the small pill, wherever the panel was opened from.
//
// Hyprland opens them through IPC (see hyprland.lua):
//   qs ipc call launcher toggle   (Super+Space, Alt+D)
//   qs ipc call power toggle      (Super+Escape)
//   qs ipc call wallpaper toggle  (from Settings, no key; the target lives in services/Wallpaper.qml)
//   qs ipc call theme toggle      (from Settings, no key; the target lives in services/ColorScheme.qml)
//   qs ipc call panel back        (the arrow in each panel's header)
//   qs ipc call calendar toggle   (or a click on the clock in the expanded island)
//   qs ipc call settings toggle   (Super+Comma, or the gear in the control center; the target lives in services/Settings.qml)
Singleton {
    id: root

    property string current: ""
    // The panel opens on the monitor that had focus when it was called.
    // Empty when Hyprland doesn't say which one; then every monitor shows it.
    property string screenName: ""

    function open(panel: string) {
        screenName = Hyprland.focusedMonitor?.name ?? "";
        current = panel;
    }

    // Switches the open panel to another one on the same monitor.
    function replace(panel: string) {
        current = panel;
    }

    function close() {
        current = "";
    }

    // Asks the island on `screen` to open its control center (Settings' back arrow).
    signal controlCenterRequested(string screen)

    // One step back, for the arrow in every panel's header: Theme and Wallpaper go back
    // to Settings, Settings to the control center, anything else closes.
    function back() {
        if (current === "theme" || current === "wallpaper") {
            replace("settings");
        } else if (current === "settings") {
            const screen = screenName;
            close();
            controlCenterRequested(screen);
        } else {
            close();
        }
    }

    function toggle(panel: string) {
        if (current === panel)
            close();
        else
            open(panel);
    }

    // Function names avoid show/hide: `qs ipc call launcher show` would clash with `qs ipc show`.
    IpcHandler {
        target: "launcher"

        function toggle(): void {
            root.toggle("launcher");
        }
        function open(): void {
            root.open("launcher");
        }
        function close(): void {
            root.close();
        }
    }

    IpcHandler {
        target: "power"

        function toggle(): void {
            root.toggle("power");
        }
        function open(): void {
            root.open("power");
        }
        function close(): void {
            root.close();
        }
    }

    IpcHandler {
        target: "calendar"

        function toggle(): void {
            root.toggle("calendar");
        }
    }

    // One step back from whatever panel is open, like its header's arrow.
    IpcHandler {
        target: "panel"

        function back(): void {
            root.back();
        }
    }
}
