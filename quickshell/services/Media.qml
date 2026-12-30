pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import qs.config

// The media player worth showing: whichever is playing, otherwise the first one found.
Singleton {
    id: root

    readonly property var players: Mpris.players.values
    // Players with a track loaded; these are the ones you can switch between.
    readonly property var withTracks: players.filter(p => (p.trackTitle ?? "") !== "")
    // The one picked by hand (cyclePlayer), while it's still around.
    property MprisPlayer chosen: null
    readonly property MprisPlayer player: (chosen && players.includes(chosen) ? chosen : null) ?? players.find(p => p.isPlaying) ?? withTracks[0] ?? players[0] ?? null

    readonly property bool hasPlayer: player !== null
    // A player that actually has a track loaded; an idle browser tab doesn't count.
    readonly property bool hasTrack: hasPlayer && (player.trackTitle ?? "") !== ""
    readonly property bool isPlaying: player?.isPlaying ?? false

    readonly property string title: player?.trackTitle || "Nothing playing"
    readonly property string artist: player?.trackArtist ?? ""
    readonly property string artUrl: player?.trackArtUrl ?? ""

    // A color taken from the cover, for the progress line and the equalizer; the accent
    // when there's no cover or it's all grey.
    readonly property color tint: {
        let best = null, bestScore = 0.18;
        for (const c of quantizer.colors) {
            const score = c.hslSaturation * Math.min(1, c.hslLightness * 2.5) * (c.hslLightness < 0.9 ? 1 : 0);
            if (score > bestScore) {
                best = c;
                bestScore = score;
            }
        }
        if (!best)
            return Theme.colors.accent;
        // Keep it readable on the dark island.
        return Qt.hsla(best.hslHue, Math.min(1, best.hslSaturation * 1.1), Math.max(0.55, Math.min(0.75, best.hslLightness)), 1);
    }

    ColorQuantizer {
        id: quantizer
        source: root.artUrl
        depth: 3
        rescaleSize: 64
    }

    // Playback progress, 0..1. Zero when the player doesn't report a length.
    readonly property real progress: player?.lengthSupported && player.length > 0 ? player.position / player.length : 0

    // Switches to the next player that has a track.
    function cyclePlayer() {
        if (withTracks.length < 2)
            return;
        chosen = withTracks[(withTracks.indexOf(player) + 1) % withTracks.length];
    }

    readonly property bool canSeek: (player?.canSeek ?? false) && progress > 0

    // Jumps to a point in the track, 0..1.
    function seek(fraction: real) {
        if (canSeek)
            player.position = Math.max(0, Math.min(1, fraction)) * player.length;
    }

    // Moves by some seconds, forward or back.
    function seekBy(seconds: real) {
        if (canSeek)
            player.position = Math.max(0, Math.min(player.length, player.position + seconds));
    }

    function togglePlaying() {
        if (player?.canTogglePlaying)
            player.togglePlaying();
    }

    function next() {
        if (player?.canGoNext)
            player.next();
    }

    function previous() {
        if (player?.canGoPrevious)
            player.previous();
    }

    // MPRIS doesn't push position updates while playing, so poll it.
    Timer {
        running: root.isPlaying
        interval: 1000
        repeat: true
        onTriggered: root.player.positionChanged()
    }
}
