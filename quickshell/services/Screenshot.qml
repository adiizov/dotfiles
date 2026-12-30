pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Screenshots through the island.
// - The picker panel (Print, or `qs ipc call screenshot panel`) takes an area, a window or
//   the screen, after an optional delay, saved or to the clipboard only. It runs hyprshot.
// - hyprshot then calls `qs ipc call screenshot taken <path>` (scripts/island-screenshot.sh),
//   and the island flashes the picture with Open, Copy path and Delete (to the trash).
//   The direct keys in hyprland.lua (Super+Shift+P and friends) end up here too.
Singleton {
    id: root

    // Kept across config reloads.
    property alias delay: state.delay             // seconds
    property alias clipboardOnly: state.clipboardOnly

    readonly property string folder: Quickshell.env("HOME") + "/Pictures/Screenshots"
    readonly property var modes: ({
            "area": "-m region",
            "window": "-m window",
            "screen": "-m output -m active"
        })

    // Takes a screenshot: "area", "window" or "screen". The panel closes first, and the
    // shot waits for the island to shrink back so it isn't in the picture.
    function capture(mode: string) {
        Panels.close();
        pending = mode;
        wait.interval = delay * 1000 + 450;
        wait.restart();
    }

    property string pending: ""

    Timer {
        id: wait
        onTriggered: {
            const args = root.modes[root.pending];
            const command = root.clipboardOnly ? `hyprshot -s ${args} --clipboard-only && qs ipc call screenshot copied` : `hyprshot -s -o "${root.folder}" ${args} -- ~/.config/quickshell/scripts/island-screenshot.sh`;
            Quickshell.execDetached(["sh", "-c", command]);
        }
    }

    function taken(path: string) {
        Activities.flash({
            kind: "screenshot",
            image: "file://" + path,
            title: "Screenshot",
            subtitle: "Copied to the clipboard",
            timeout: 6000,
            action: () => Quickshell.execDetached(["xdg-open", path]),
            buttons: [
                {
                    text: "Open",
                    action: () => Quickshell.execDetached(["xdg-open", path])
                },
                {
                    text: "Copy path",
                    action: () => Quickshell.execDetached(["wl-copy", path])
                },
                {
                    text: "Delete",
                    action: () => {
                        Quickshell.execDetached(["gio", "trash", path]);
                        Activities.flash({
                            kind: "screenshot-trash",
                            title: "Screenshot moved to the trash",
                            timeout: 1500
                        });
                    }
                }
            ]
        });
    }

    PersistentProperties {
        id: state
        reloadableId: "screenshot"

        property int delay: 0
        property bool clipboardOnly: false
    }

    IpcHandler {
        target: "screenshot"

        function taken(path: string): void {
            root.taken(path);
        }
        function copied(): void {
            Activities.flash({
                kind: "screenshot",
                icon: "camera",
                title: "Screenshot copied",
                timeout: 1500
            });
        }
        // "area", "window" or "screen", with the panel's delay and clipboard choice.
        function capture(mode: string): void {
            root.capture(mode);
        }
        function panel(): void {
            Panels.toggle("screenshot");
        }
    }
}
