pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// User-tunable sizes, changed from the settings panel (Super+Comma) and saved between runs.
// Theme.qml reads them, so everything that sizes itself from Theme follows along.
//
//   qs ipc call settings toggle         shows the settings panel in the island
//   qs ipc call settings barHeight 36   sets the collapsed pill's height
//   qs ipc call settings fontSize 15    sets the base font size
Singleton {
    id: root

    readonly property int minBarHeight: 26
    readonly property int maxBarHeight: 48
    readonly property int defaultBarHeight: 34

    readonly property int minFontSize: 11
    readonly property int maxFontSize: 20
    // Every font in the shell is designed against this size; Theme scales them by fontSize / it.
    readonly property int defaultFontSize: 15

    readonly property int barHeight: clamp(state.barHeight || defaultBarHeight, minBarHeight, maxBarHeight)
    readonly property int fontSize: clamp(state.fontSize || defaultFontSize, minFontSize, maxFontSize)

    function clamp(value: real, low: real, high: real): real {
        return Math.max(low, Math.min(high, Math.round(value)));
    }

    function setBarHeight(value: real) {
        state.barHeight = clamp(value, minBarHeight, maxBarHeight);
    }

    function setFontSize(value: real) {
        state.fontSize = clamp(value, minFontSize, maxFontSize);
    }

    IpcHandler {
        target: "settings"

        function toggle(): void {
            Panels.toggle("settings");
        }
        function open(): void {
            Panels.open("settings");
        }
        function close(): void {
            Panels.close();
        }
        function barHeight(value: int): void {
            root.setBarHeight(value);
        }
        function fontSize(value: int): void {
            root.setFontSize(value);
        }
    }

    FileView {
        path: Quickshell.statePath("settings.json")
        onAdapterUpdated: writeAdapter()
        // A missing file just means the defaults.
        printErrors: false

        JsonAdapter {
            id: state
            property int barHeight: 0
            property int fontSize: 0
        }
    }
}
