pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Pipewire

// Whether the mic is being recorded or the screen shared, for the island's privacy dots.
// Each one flashes once when it starts.
Singleton {
    id: root

    // Recording streams; peak meters (pavucontrol and friends) don't count.
    readonly property var micStreams: Pipewire.nodes.values.filter(n => n.type === PwNodeType.AudioInStream && !(n.properties?.["media.name"] ?? "").includes("Peak detect"))
    readonly property bool micInUse: micStreams.length > 0
    readonly property string micApps: [...new Set(micStreams.map(n => n.properties?.["application.name"] || n.name))].join(", ")

    property bool screencast: false

    onMicInUseChanged: {
        if (micInUse)
            Activities.flash({
                kind: "mic",
                icon: "mic",
                title: "Microphone in use",
                subtitle: micApps
            });
    }

    onScreencastChanged: {
        if (screencast)
            Activities.flash({
                kind: "screen",
                icon: "screen",
                title: "Screen is being shared"
            });
    }

    // Pipewire fills in a node's properties only while something tracks it.
    PwObjectTracker {
        objects: root.micStreams
    }

    Timer {
        id: settle
        interval: 1200
        onTriggered: root.screencast = true
    }

    Connections {
        target: Hyprland

        // data: "<state>,<owner>", state 1 while a screencast runs. A screenshot is a
        // screencast too, for a split second, so it only counts once it lasts.
        function onRawEvent(event) {
            if (event.name !== "screencast")
                return;
            if (event.data.startsWith("1")) {
                settle.restart();
            } else {
                settle.stop();
                root.screencast = false;
            }
        }
    }
}
