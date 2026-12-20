pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// Volume, mute and choice of the output device.
Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink

    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property string sinkName: sink?.description || sink?.nickname || "No output"

    // Real output devices only, not per-app streams.
    readonly property var sinks: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n.audio)

    function setVolume(value: real) {
        if (sink?.audio)
            sink.audio.volume = Math.max(0, Math.min(1, value));
    }

    function changeVolume(delta: real) {
        setVolume(volume + delta);
    }

    function toggleMute() {
        if (sink?.audio)
            sink.audio.muted = !sink.audio.muted;
    }

    // Switches to the next output device, wrapping around.
    function nextSink() {
        if (sinks.length < 2)
            return;
        const next = (sinks.indexOf(sink) + 1) % sinks.length;
        Pipewire.preferredDefaultAudioSink = sinks[next];
    }

    // Pipewire only fills in a node's audio properties while something tracks it.
    PwObjectTracker {
        objects: [root.sink]
    }
}
