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
        readonly property color shadow: "#8c000000"
        // A hairline around the island, so it stays visible on a dark wallpaper too
        // (the island is always dark; the shadow only helps on light wallpapers).
        readonly property color islandOutline: Qt.alpha(text, 0.14)
        // The mic-in-use mark, orange like the iPhone's. (Screen sharing uses `critical`.)
        readonly property color warning: "#ff9f0a"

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

        // Every size in the shell is written for the default font size (15 px); this scales
        // it to the one chosen in the settings panel. Very large type (the lock clock) stays put.
        readonly property real scale: Settings.fontSize / Settings.defaultFontSize

        function px(size: real): int {
            return Math.round(size * scale);
        }
    }

    readonly property QtObject shape: QtObject {
        // Corner smoothing for SmoothRectangle: 0 is a plain rounded corner, 0.6 matches iOS.
        readonly property real smoothing: 0.6
    }

    readonly property QtObject island: QtObject {
        readonly property int topMargin: 8
        readonly property int padding: 14

        readonly property int collapsedHeight: Settings.barHeight // set in the settings panel
        // The pill grows with what it shows (see CollapsedContent), never below collapsedWidth.
        readonly property int collapsedWidth: 104
        readonly property int pillPadding: 18

        readonly property int expandedWidth: 600
        // Panels (control center, theme, settings, wallpaper) stay wider than the hover view.
        readonly property int panelWidth: 680
        readonly property int expandedHeight: 80
        readonly property int expandedRadius: 26

        // Leaving the expanded island is forgiving: it closes only once the pointer is
        // `hoverSlack` px past its sides or bottom, and then only after `collapseDelay` ms,
        // cancelled if the pointer comes back. Opening still needs the pill itself.
        readonly property int collapseDelay: 350
        readonly property int hoverSlack: 24

        // Flashes (services/Activities.qml): a level bar is osdWidth x osdHeight; a message
        // grows with its text from flashWidth up to flashMaxWidth, flashHeight with two lines.
        readonly property int osdWidth: 260
        readonly property int osdHeight: 40
        readonly property int osdTimeout: 1500 // how long a level stays after the last change
        readonly property int flashWidth: 260
        readonly property int flashMinWidth: 160 // a message is never narrower
        readonly property int flashMaxWidth: 560 // room for a screenshot's buttons
        readonly property int flashHeight: 56
        readonly property int flashTimeout: 2200

        // Notification pop-up. Hovering it pauses the countdown.
        readonly property int popupWidth: 420
        readonly property int popupTimeout: 5000
        readonly property int popupCriticalTimeout: 10000
        readonly property int swipeDistance: 80 // a sideways drag past this dismisses it
    }

    readonly property QtObject controlCenter: QtObject {
        readonly property int padding: 16
        readonly property int spacing: 10
        readonly property int radius: 28
        readonly property int tileHeight: 56
        readonly property int sliderHeight: 40
        readonly property int maxHeight: 820 // past this the notification list scrolls
    }

    readonly property QtObject screenshot: QtObject {
        readonly property int width: 460
        readonly property int padding: 16
        readonly property int radius: 28
        readonly property int tileHeight: 86
    }

    readonly property QtObject timer: QtObject {
        readonly property int width: 400
        readonly property int padding: 16
        readonly property int radius: 28
    }

    readonly property QtObject calendar: QtObject {
        readonly property int cell: 42
        readonly property int padding: 16
        readonly property int width: 7 * cell + 2 * padding
        readonly property int radius: 28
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

    // The settings, theme and wallpaper panels share one look: as wide as the expanded
    // island, a title row, and a three-column grid that scrolls past `maxRows`.
    readonly property QtObject panel: QtObject {
        readonly property int width: island.panelWidth
        readonly property int padding: 16
        readonly property int spacing: 10
        readonly property int headerHeight: 30
        readonly property int radius: 28
        readonly property int columns: 3
        readonly property int cellWidth: Math.floor((width - 2 * padding - (columns - 1) * spacing) / columns)
    }

    readonly property QtObject picker: QtObject {
        readonly property int columns: panel.columns
        readonly property int maxRows: 3 // past this the grid scrolls
        readonly property int tileWidth: panel.cellWidth
        readonly property int tileHeight: Math.round(tileWidth * 9 / 16) // like the screen
        readonly property int tileRadius: 12
        readonly property int spacing: panel.spacing
        readonly property int padding: panel.padding
        readonly property int headerHeight: panel.headerHeight
        readonly property int radius: panel.radius
        readonly property int width: panel.width
    }

    readonly property QtObject themes: QtObject {
        readonly property int columns: panel.columns
        // Enough to show every theme without scrolling, so the wallpaper styles at the top
        // (Auto first) are never hidden; past this the grid scrolls.
        readonly property real visibleRows: 5
        readonly property int cardWidth: panel.cellWidth
        readonly property int cardHeight: 84
        readonly property int cardRadius: 14
        readonly property int spacing: panel.spacing
        readonly property int padding: panel.padding
        readonly property int headerHeight: panel.headerHeight
        readonly property int radius: panel.radius
        readonly property int width: panel.width
    }

    readonly property QtObject settings: QtObject {
        readonly property int width: panel.width
        readonly property int padding: panel.padding
        readonly property int radius: panel.radius
        readonly property int sliderRowHeight: 74 // label + value above the slider
        readonly property int linkRowHeight: 40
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
