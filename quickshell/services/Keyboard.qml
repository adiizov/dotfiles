pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland

// The keyboard layout. Switching it (Alt+Shift) flashes "EN" / "RU" on the island.
Singleton {
    id: root

    property string layout: ""
    readonly property string code: shortCode(layout)

    // "English (US)" -> "EN", "Russian" -> "RU"; other layouts get their first two letters.
    function shortCode(name: string): string {
        const known = {
            "English": "EN",
            "Russian": "RU",
            "Ukrainian": "UA",
            "German": "DE"
        };
        const word = name.split(" ")[0];
        return known[word] ?? word.slice(0, 2).toUpperCase();
    }

    Connections {
        target: Hyprland

        // data: "<keyboard name>,<layout name>". Every keyboard device reports the switch;
        // a flash of the same kind updates in place, so they show as one.
        function onRawEvent(event) {
            if (event.name !== "activelayout")
                return;
            const name = event.data.slice(event.data.lastIndexOf(",") + 1);
            if (name === "" || name === root.layout)
                return;
            root.layout = name;
            Activities.flash({
                kind: "layout",
                glyph: root.code,
                title: name,
                timeout: 1200
            });
        }
    }
}
