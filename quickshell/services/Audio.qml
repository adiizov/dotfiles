pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// Volume, mute and choice of the output and input devices.
Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink

    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property string sinkName: sink?.description || sink?.nickname || "No output"

    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property real sourceVolume: source?.audio?.volume ?? 0
    readonly property bool sourceMuted: source?.audio?.muted ?? false

    // Real devices only, not per-app streams.
    readonly property var sinks: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n.audio)
    readonly property var sources: Pipewire.nodes.values.filter(n => !n.isSink && !n.isStream && n.audio)

    function deviceName(node: PwNode): string {
        return node?.description || node?.nickname || node?.name || "Unknown device";
    }

    function setSink(node: PwNode) {
        Pipewire.preferredDefaultAudioSink = node;
    }

    function setSource(node: PwNode) {
        Pipewire.preferredDefaultAudioSource = node;
    }

    function setSourceVolume(value: real) {
        if (source?.audio)
            source.audio.volume = Math.max(0, Math.min(1, value));
    }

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

    function toggleSourceMute() {
        if (source?.audio)
            source.audio.muted = !source.audio.muted;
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
        objects: [root.sink, root.source]
    }
}
