pragma Singleton

import QtQuick
import Quickshell
import qs.services

// Single source of truth for colors, typography, geometry and motion.
// Every component reads from here, so restyling the shell means editing this file only.
Singleton {
    // The colors come from the active color scheme (services/ColorScheme.qml) and
    // glide to new values when it changes.
    readonly property QtObject colors: QtObject {
        readonly property var scheme: ColorScheme.palette

        property color island: scheme.island
        property color surface: scheme.surface
        property color surfaceHover: scheme.surfaceHover
        property color border: scheme.border
        property color track: scheme.track
        property color text: scheme.text
        property color subtext: scheme.subtext
        property color muted: scheme.muted
        property color accent: scheme.accent
        property color accentText: scheme.accentText // text and icons drawn on top of accent
        property color critical: scheme.critical
        readonly property color shadow: "#73000000"

        Behavior on island { ColorAnimation { duration: Theme.motion.duration } }
        Behavior on surface { ColorAnimation { duration: Theme.motion.duration } }
        Behavior on surfaceHover { ColorAnimation { duration: Theme.motion.duration } }
        Behavior on border { ColorAnimation { duration: Theme.motion.duration } }
        Behavior on track { ColorAnimation { duration: Theme.motion.duration } }
        Behavior on text { ColorAnimation { duration: Theme.motion.duration } }
        Behavior on subtext { ColorAnimation { duration: Theme.motion.duration } }
        Behavior on muted { ColorAnimation { duration: Theme.motion.duration } }
        Behavior on accent { ColorAnimation { duration: Theme.motion.duration } }
        Behavior on accentText { ColorAnimation { duration: Theme.motion.duration } }
        Behavior on critical { ColorAnimation { duration: Theme.motion.duration } }
    }

    readonly property QtObject fonts: QtObject {
        readonly property string sans: "Adwaita Sans"
        readonly property string mono: "JetBrainsMono Nerd Font"
    }

    readonly property QtObject shape: QtObject {
        // Corner smoothing for SmoothRectangle: 0 is a plain rounded corner, 0.6 matches iOS.
        readonly property real smoothing: 0.6
    }

    readonly property QtObject island: QtObject {
        readonly property int topMargin: 8
        readonly property int padding: 14

        readonly property int collapsedHeight: 34
        readonly property int collapsedWidth: 104
        readonly property int collapsedPlayingWidth: 136

        readonly property int expandedWidth: 680
        readonly property int expandedHeight: 80
        readonly property int expandedRadius: 26

        // Grace period before collapsing, so brushing past the edge doesn't flicker.
        readonly property int collapseDelay: 180

        // Volume / brightness indicator.
        readonly property int osdWidth: 260
        readonly property int osdHeight: 40
        readonly property int osdTimeout: 1500 // how long it stays after the last change

        // Notification pop-up. Hovering it pauses the countdown.
        readonly property int popupWidth: 420
        readonly property int popupTimeout: 5000
        readonly property int popupCriticalTimeout: 10000
    }

    readonly property QtObject controlCenter: QtObject {
        readonly property int padding: 16
        readonly property int spacing: 10
        readonly property int radius: 28
        readonly property int tileHeight: 56
        readonly property int sliderHeight: 40
        readonly property int maxHeight: 820 // past this the notification list scrolls
    }

    readonly property QtObject launcher: QtObject {
        readonly property int width: 560
        readonly property int padding: 12
        readonly property int spacing: 10
        readonly property int radius: 28
        readonly property int searchHeight: 44
        readonly property int rowHeight: 50
        readonly property int rowRadius: 12
        readonly property int maxRows: 7 // past this the list scrolls
    }

    readonly property QtObject power: QtObject {
        readonly property int padding: 12
        readonly property int spacing: 8
        readonly property int radius: 28
        readonly property int tileWidth: 96
        readonly property int tileHeight: 80
        readonly property int tileRadius: 18
    }

    readonly property QtObject picker: QtObject {
        readonly property int columns: 4
        readonly property int maxRows: 3 // past this the grid scrolls
        readonly property int tileWidth: 150
        readonly property int tileHeight: 84 // 16:9, like the screen
        readonly property int tileRadius: 12
        readonly property int spacing: 10
        readonly property int padding: 12
        readonly property int headerHeight: 32
        readonly property int radius: 28
        readonly property int width: 2 * padding + columns * tileWidth + (columns - 1) * spacing
    }

    readonly property QtObject auth: QtObject {
        readonly property int width: 560
        readonly property int padding: 16
        readonly property int radius: 28
    }

    readonly property QtObject motion: QtObject {
        // Fast start, settles without overshoot. Hyprland's animation curve should match it.
        readonly property list<real> curve: [0.16, 1, 0.3, 1, 1, 1]
        readonly property int duration: 420
        readonly property int fast: 200
    }
}
