pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Live activities: the one way anything in the shell puts something on the island.
//
// A flash is a short, self-dismissing bubble. Call `flash({...})` with:
//   kind      what it is ("volume", "brightness", "layout", "screenshot", "timer", ...);
//             a flash of the same kind updates in place instead of restarting the morph
//   title     main line
//   subtitle  second line (optional)
//   glyph     short text shown big in the icon slot, like "RU" (optional)
//   icon      named icon for the slot: "volume", "brightness", "mic", "screen",
//             "bluetooth", "timer", "camera" (optional)
//   image     a picture shown instead of the icon, like a screenshot (optional)
//   level     0..1 shows a level bar instead of the text lines (optional)
//   muted     the level bar is greyed out (optional)
//   critical  drawn in the critical color and stays until clicked (optional)
//   timeout   ms before it goes away (optional, Theme.island.flashTimeout)
//   action    function run when the flash is clicked (optional)
//   buttons   [{ text, action }] shown on the right; each closes the flash (optional)
//
// Every island shows the same flash; it's passive and never takes the keyboard.
// Scripts can flash a message too: qs ipc call island flash "Title" "Subtitle"
Singleton {
    id: root

    property var current: null
    // Bumped on every flash, so views can tell a new flash from an update.
    property int serial: 0

    function flash(spec: var) {
        const sameKind = current !== null && current.kind === spec.kind;
        current = spec;
        if (!sameKind)
            serial++;
        timer.interval = spec.timeout ?? 2200; // Theme.island.flashTimeout
        if (spec.critical && spec.timeout === undefined)
            timer.stop();
        else
            timer.restart();
    }

    function dismiss() {
        timer.stop();
        current = null;
    }

    // Runs the flash's action, if any, and closes it.
    function activate() {
        const action = current?.action;
        dismiss();
        if (action)
            action();
    }

    // Runs one of the flash's buttons and closes it.
    function press(index: int) {
        const action = current?.buttons?.[index]?.action;
        dismiss();
        if (action)
            action();
    }

    // Holds the flash still while the pointer is on it.
    function hold(held: bool) {
        if (!current)
            return;
        if (held)
            timer.stop();
        else if (!current.critical || current.timeout !== undefined)
            timer.restart();
    }

    Timer {
        id: timer
        onTriggered: root.current = null
    }

    IpcHandler {
        target: "island"

        function flash(title: string, subtitle: string): void {
            root.flash({
                kind: "message",
                title: title,
                subtitle: subtitle
            });
        }
        function dismiss(): void {
            root.dismiss();
        }
    }
}
