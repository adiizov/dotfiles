pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// The media player worth showing: whichever is playing, otherwise the first one found.
Singleton {
    id: root

    readonly property var players: Mpris.players.values
    readonly property MprisPlayer player: players.find(p => p.isPlaying) ?? players[0] ?? null

    readonly property bool hasPlayer: player !== null
    // A player that actually has a track loaded; an idle browser tab doesn't count.
    readonly property bool hasTrack: hasPlayer && (player.trackTitle ?? "") !== ""
    readonly property bool isPlaying: player?.isPlaying ?? false

    readonly property string title: player?.trackTitle || "Nothing playing"
    readonly property string artist: player?.trackArtist ?? ""
    readonly property string artUrl: player?.trackArtUrl ?? ""

    // Playback progress, 0..1. Zero when the player doesn't report a length.
    readonly property real progress: player?.lengthSupported && player.length > 0 ? player.position / player.length : 0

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
