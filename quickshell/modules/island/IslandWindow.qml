import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.services
import qs.config
import qs.components

// A transparent layer-shell surface at the top of one screen.
// It is sized for the island's largest state and never resizes; the island morphs inside it.
// Input and hover use a still rectangle of the island's target size (`hitArea`), so clicks
// anywhere else reach the windows below.
// Over a real fullscreen window (a game, a video) the resting pill slides up out of sight;
// pushing the pointer against the top edge brings it back, and so does anything that
// needs you (a notification, a flash, a panel).
PanelWindow {
    id: root

    required property ShellScreen modelData

    // Room around the island so its shadow isn't clipped.
    readonly property int shadowRoom: 24

    screen: modelData
    anchors.top: true
    implicitWidth: Math.max(Theme.island.expandedWidth, Theme.island.panelWidth) + 2 * shadowRoom
    implicitHeight: Theme.island.topMargin + Math.max(Theme.island.expandedHeight, Theme.controlCenter.maxHeight) + shadowRoom
    color: "transparent"

    // Reserve space for the collapsed pill only; the expanded island floats over windows.
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: Theme.island.topMargin + Theme.island.collapsedHeight

    WlrLayershell.namespace: "quickshell:island"
    // Over a fullscreen window the Top layer is hidden, so the island moves up to Overlay
    // there; that's how a notification still reaches you during a game or a video.
    WlrLayershell.layer: fullscreen ? WlrLayer.Overlay : WlrLayer.Top
    // Whatever was opened on purpose takes the keyboard, so Escape reaches the island
    // and not the window underneath.
    readonly property bool wantsKeyboard: island.opened

    // Take the keyboard only while there's something to type into.
    WlrLayershell.keyboardFocus: wantsKeyboard ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    // Clicking anywhere outside the island closes what's open; for a password
    // prompt that means cancelling the request, so nothing is left half-approved.
    // The grab starts a moment after the mode opens: requested in the same frame
    // that the surface asks for keyboard focus, Hyprland clears it straight away.
    HyprlandFocusGrab {
        id: grab
        windows: [root]
        // Dropping the grab ourselves on a mode change isn't a click outside.
        property bool resetting: false
        onCleared: {
            if (!resetting)
                island.close();
        }
    }

    Timer {
        id: grabDelay
        interval: 100
        onTriggered: grab.active = true
    }

    // Opening the notification reply field doesn't change the mode, but it does want
    // the keyboard, and with it the click-outside grab.
    onWantsKeyboardChanged: {
        if (wantsKeyboard)
            grabDelay.restart();
    }

    Connections {
        target: island
        function onModeChanged() {
            grab.resetting = true;
            grab.active = false;
            grab.resetting = false;
            if (root.wantsKeyboard)
                grabDelay.restart();
        }
    }

    // Whether a window on this monitor's workspace is truly fullscreen (not just maximized,
    // which keeps the island's reserved strip).
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(modelData)
    readonly property bool fullscreen: (monitor?.activeWorkspace?.hasFullscreen ?? false) && monitor.activeWorkspace.toplevels.values.some(t => t.lastIpcObject?.fullscreen === 2)
    property bool peeking: false
    readonly property bool tucked: fullscreen && island.mode === "collapsed" && !peeking

    // Toplevels' fullscreen state only refreshes on request.
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (["fullscreen", "workspacev2", "activewindowv2", "closewindow", "movewindowv2"].includes(event.name))
                Hyprland.refreshToplevels();
        }
    }

    mask: Region {
        item: hitArea

        Region {
            item: peekStrip
        }
    }

    // A thin strip at the top edge that brings a tucked island back.
    Item {
        id: peekStrip
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        width: root.tucked ? Theme.island.collapsedWidth * 2 : 0
        height: root.tucked ? 2 : 0

        HoverHandler {
            onHoveredChanged: {
                if (hovered)
                    root.peeking = true;
            }
        }
    }

    // Stays out until the pointer leaves the island again.
    Connections {
        target: island
        function onHoveredChanged() {
            if (!island.hovered)
                root.peeking = false;
        }
    }

    // Where the island is headed: the target size of its mode, at its place, without the
    // animation. Hover is read here, because on the growing island itself it flickers.
    // The island is its child, so everything inside the island still gets hover too.
    // Expanded, it reaches `hoverSlack` past the island's sides and bottom, so slipping
    // just off the edge doesn't close it.
    Item {
        id: hitArea

        readonly property int slack: island.mode === "expanded" ? Theme.island.hoverSlack : 0

        anchors.top: parent.top
        anchors.topMargin: root.tucked ? -(Theme.island.collapsedHeight + root.shadowRoom) : Theme.island.topMargin
        anchors.horizontalCenter: parent.horizontalCenter
        width: island.targetWidth + 2 * slack

        Behavior on anchors.topMargin {
            MotionAnimation {}
        }
        height: island.targetHeight + slack

        HoverHandler {
            id: hitHover
        }

        // A held mouse button keeps the island open, even if the pointer drifts off.
        PointHandler {
            id: hitPress
            acceptedButtons: Qt.LeftButton
        }

        RectangularShadow {
            anchors.fill: island
            radius: island.radius
            blur: 18
            offset.y: 3
            color: Theme.colors.shadow
        }

        // One Escape for every mode: closes the island, whichever panel or page is open.
        // A shortcut is seen before any focused item's own key handling.
        Shortcut {
            sequence: "Escape"
            enabled: root.wantsKeyboard
            onActivated: island.close()
        }

        Island {
            id: island
            hovered: hitHover.hovered
            held: hitPress.active
            screenName: root.modelData.name
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }
}
