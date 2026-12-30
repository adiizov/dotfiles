pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Shows a screenshot on the island right after it's taken. hyprshot (see hyprland.lua)
// saves it, copies it to the clipboard and then calls:
//   qs ipc call screenshot taken <path>
// Clicking the flash opens the picture.
Singleton {
    id: root

    function taken(path: string) {
        Activities.flash({
            kind: "screenshot",
            image: "file://" + path,
            title: "Screenshot",
            subtitle: "Copied · click to open",
            timeout: 4000,
            action: () => Quickshell.execDetached(["xdg-open", path])
        });
    }

    IpcHandler {
        target: "screenshot"

        function taken(path: string): void {
            root.taken(path);
        }
    }
}
