import QtQuick
import Quickshell.Services.Notifications
import qs.config
import qs.services
import qs.components
import qs.modules.controlcenter
import qs.modules.launcher
import qs.modules.auth
import qs.modules.calendar
import qs.modules.timer
import qs.modules.screenshot
import qs.modules.power
import qs.modules.settings
import qs.modules.theme
import qs.modules.wallpaper

// The island: one surface that morphs between eleven modes.
//
// - "power":        lock, suspend, log out, reboot, power off. Opened with Super+Escape.
// - "wallpaper":    the wallpaper picker. Opened from Settings.
// - "theme":        the color theme panel. Opened from Settings.
// - "calendar":     a month calendar. Opened by clicking the clock in the expanded view.
// - "timer":        the timer and stopwatch with a dial. From the control center, the expanded view
//                   or `qs ipc call timer panel`.
// - "screenshot":   the screenshot picker (area, window, screen). Print, or `qs ipc call screenshot panel`.
// - "settings":     bar height, font size, and links to the theme and wallpaper panels. Super+Comma, or the gear in the control center.
// - "auth":         a password prompt when the system asks for elevated rights.
// - "launcher":     the app launcher. Opened with Alt+D on the focused monitor.
// - "collapsed":    the compact clock pill.
// - "flash":        a live activity (services/Activities.qml): the volume or brightness bar,
//                   the keyboard layout, a screenshot, a timer going off and so on.
// - "notification": new notifications, one at a time in the order they came. Hovering pauses
//                   the countdown. Silenced in Peace mode.
// - "expanded":  media, clock and status. Hover opens it; leaving closes it once the
//                pointer is a little past its edge and a short grace period has passed. Clicking empty space pins it open; clicking again unpins.
// - "control":   the control center. Opened from the status pill, closed with its back arrow.
//
// Anything opened on purpose (a panel, the control center, a password prompt) is `opened`:
// it takes the keyboard, and Escape or a click outside closes it through `close()`
// (see IslandWindow). New panels get this for free; they don't handle Escape themselves.
//
// Buttons are MouseAreas stacked above the background, so they take their own clicks
// and never toggle the pin.
Item {
    id: root

    // Name of the monitor this island is on; the launcher opens only on the focused one.
    property string screenName

    property bool pinned: false
    // Set when a panel closes with the pointer still over the island, so the island goes
    // straight back to the pill instead of opening the expanded view; cleared once the
    // pointer leaves, so the next hover opens it as usual.
    property bool hoverSuppressed: false
    property bool controlCenterOpen: false
    // Notifications waiting to pop up, oldest first; the first one is on screen.
    property list<Notification> popupQueue: []
    readonly property Notification popupNotification: popupQueue.length > 0 ? popupQueue[0] : null

    // The panel (launcher or power menu) open on this monitor, or "".
    readonly property string panel: Panels.screenName === "" || Panels.screenName === screenName ? Panels.current : ""

    // Something opened on purpose is showing, rather than the pill, a hover or a popup.
    readonly property bool opened: Polkit.active || panel !== "" || controlCenterOpen || (mode === "notification" && popup.replying)

    // Closes whatever is open, back to the pill. A password prompt is cancelled, so
    // nothing is left half-approved.
    function close() {
        if (Polkit.active)
            Polkit.cancel();
        if (panel !== "")
            Panels.close();
        controlCenterOpen = false;
        if (popup.replying)
            nextPopup();
    }

    // Moves on to the next waiting notification, or closes the pop-up.
    function nextPopup() {
        popupQueue = popupQueue.slice(1);
        startPopup();
    }

    function startPopup() {
        const head = popupNotification;
        if (!head) {
            popupTimer.stop();
            return;
        }
        const critical = head.urgency === NotificationUrgency.Critical;
        popupTimer.interval = critical ? Theme.island.popupCriticalTimeout : Theme.island.popupTimeout;
        if (hovered)
            popupTimer.stop(); // it starts once the pointer leaves
        else
            popupTimer.restart();
    }

    readonly property string mode: {
        if (Polkit.active)
            return "auth";
        if (panel !== "")
            return panel; // "launcher", "power", "wallpaper", "theme", "settings" or "calendar"
        if (controlCenterOpen)
            return "control";
        if (popupNotification)
            return "notification";
        // A flash you can click (a screenshot) or one that waits for you (a timer going
        // off) holds its place under the pointer instead of turning into the hover view.
        if (Activities.current && !pinned && (Activities.current.action || Activities.current.critical))
            return "flash";
        if (pinned || held || (hovered && !hoverSuppressed) || collapseDelay.running)
            return "expanded";
        if (Activities.current)
            return "flash";
        return "collapsed";
    }

    // The size the current mode wants. The island animates toward it; IslandWindow catches
    // the hover and input on a still rectangle of this size, not on the moving island.
    readonly property real targetWidth: {
        switch (mode) {
        case "collapsed":
            return Math.max(Theme.island.collapsedWidth, collapsed.implicitWidth + 2 * Theme.island.pillPadding);
        case "flash":
            return flash.implicitWidth;
        case "notification":
            return Theme.island.popupWidth;
        case "launcher":
            return Theme.launcher.width;
        case "auth":
            return Theme.auth.width;
        case "power":
            return powerMenu.implicitWidth;
        case "wallpaper":
            return Theme.picker.width;
        case "theme":
            return Theme.themes.width;
        case "settings":
            return Theme.settings.width;
        case "calendar":
            return Theme.calendar.width;
        case "timer":
            return Theme.timer.width;
        case "screenshot":
            return Theme.screenshot.width;
        case "control":
            return Theme.island.panelWidth;
        default:
            return Theme.island.expandedWidth;
        }
    }
    readonly property real targetHeight: {
        switch (mode) {
        case "collapsed":
            return Theme.island.collapsedHeight;
        case "flash":
            return flash.implicitHeight;
        case "expanded":
            return Theme.island.expandedHeight;
        case "notification":
            return popup.implicitHeight;
        case "launcher":
            return launcher.implicitHeight;
        case "auth":
            return authCard.implicitHeight;
        case "power":
            return powerMenu.implicitHeight;
        case "wallpaper":
            return wallpaperPicker.implicitHeight;
        case "theme":
            return themePicker.implicitHeight;
        case "settings":
            return settingsPanel.implicitHeight;
        case "calendar":
            return calendarPanel.implicitHeight;
        case "timer":
            return timerPanel.implicitHeight;
        case "screenshot":
            return screenshotPanel.implicitHeight;
        default:
            return controlCenter.implicitHeight;
        }
    }

    implicitWidth: targetWidth
    implicitHeight: targetHeight

    // Fully round while it's a pill, softer corners as it grows.
    readonly property real radius: {
        switch (mode) {
        case "control":
            return Theme.controlCenter.radius;
        case "launcher":
            return Theme.launcher.radius;
        case "auth":
            return Theme.auth.radius;
        case "power":
            return Theme.power.radius;
        case "wallpaper":
            return Theme.picker.radius;
        case "theme":
            return Theme.themes.radius;
        case "settings":
            return Theme.settings.radius;
        case "calendar":
            return Theme.calendar.radius;
        case "timer":
            return Theme.timer.radius;
        case "screenshot":
            return Theme.screenshot.radius;
        default:
            return Math.min(height / 2, Theme.island.expandedRadius);
        }
    }

    clip: true

    Behavior on implicitWidth {
        MotionAnimation {}
    }

    Behavior on implicitHeight {
        MotionAnimation {}
    }

    // Whether the pointer is over the island. Set by IslandWindow, which tracks it on a
    // still rectangle of the target size: a hover test on the island itself flips on and
    // off every frame while the island grows under a resting pointer.
    property bool hovered: false
    // Whether a mouse button is held down on the island (set by IslandWindow).
    property bool held: false

    onHeldChanged: {
        if (!held && !hovered)
            collapseDelay.restart();
    }

    onHoveredChanged: {
        if (!hovered) {
            if (root.hoverSuppressed)
                root.hoverSuppressed = false;
            else
                collapseDelay.restart();
        }

        // Hold a pop-up still while the pointer is on it.
        if (root.popupNotification && !popup.replying) {
            if (hovered)
                popupTimer.stop();
            else
                popupTimer.restart();
        }
    }

    Timer {
        id: collapseDelay
        interval: Theme.island.collapseDelay
    }

    // The volume or brightness bar, as a flash. Every island hears the same change, so
    // only the first one creates the flash; it's shared through Activities.
    function showLevel(kind: string) {
        if (osdArmed.running || osdSuppressed.running)
            return;
        const volume = kind === "volume";
        Activities.flash({
            kind: kind,
            icon: kind,
            level: volume ? Math.min(Audio.volume, 1) : Brightness.value,
            muted: volume && Audio.muted,
            timeout: Theme.island.osdTimeout
        });
    }

    Timer {
        id: popupTimer
        onTriggered: {
            if (!popup.replying)
                root.nextPopup();
        }
    }

    Connections {
        target: Notifications

        function onReceived(notification) {
            if (Notifications.peace || root.controlCenterOpen)
                return;
            root.popupQueue = [...root.popupQueue, notification];
            if (root.popupQueue.length === 1)
                root.startPopup();
        }

        // Drop the ones dismissed elsewhere (the control center, another monitor).
        function onListChanged() {
            const kept = root.popupQueue.filter(n => Notifications.list.includes(n));
            if (kept.length === root.popupQueue.length)
                return;
            const headGone = kept[0] !== root.popupQueue[0];
            root.popupQueue = kept;
            if (headGone)
                root.startPopup();
        }
    }

    // Levels arrive on startup and when the output device switches; those aren't
    // the user's changes, so the indicator stays quiet for a moment after either.
    Timer {
        id: osdArmed
        interval: 1000
        running: true
    }

    Timer {
        id: osdSuppressed
        interval: 500
    }

    Connections {
        target: Audio

        function onSinkChanged() {
            osdSuppressed.restart();
        }
        function onVolumeChanged() {
            root.showLevel("volume");
        }
        function onMutedChanged() {
            root.showLevel("volume");
        }
    }

    Connections {
        target: Brightness

        // The first reading comes in before `available` turns true, so it doesn't count.
        function onValueChanged() {
            if (Brightness.available)
                root.showLevel("brightness");
        }
    }

    SmoothRectangle {
        anchors.fill: parent
        radius: root.radius
        color: Theme.colors.island
        readonly property bool critical: (root.mode === "notification" && popup.critical) || (root.mode === "flash" && flash.critical)
        borderWidth: 1
        borderColor: critical ? Theme.colors.critical : Theme.colors.islandOutline
    }

    // Catches clicks on empty space to pin or unpin the expanded island.
    MouseArea {
        anchors.fill: parent
        enabled: root.mode === "collapsed" || root.mode === "expanded"
        onClicked: root.pinned = !root.pinned
    }

    CollapsedContent {
        id: collapsed
        anchors.centerIn: parent
        shown: root.mode === "collapsed"
    }

    NotificationPopup {
        id: popup
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        width: Theme.island.popupWidth
        notification: root.popupNotification
        waiting: Math.max(0, root.popupQueue.length - 1)
        shown: root.mode === "notification"
        onCloseRequested: root.nextPopup()
    }

    FlashContent {
        id: flash
        anchors.centerIn: parent
        width: implicitWidth
        height: implicitHeight
        shown: root.mode === "flash"
    }

    // Laid out at full size from the start, so the island's edges reveal it
    // instead of the content reflowing while the island grows.
    ExpandedContent {
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        width: Theme.island.expandedWidth
        height: Theme.island.expandedHeight
        shown: root.mode === "expanded"
        onControlCenterRequested: root.controlCenterOpen = true
    }

    AuthCard {
        id: authCard
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        width: Theme.auth.width
        shown: root.mode === "auth"
    }

    PowerMenu {
        id: powerMenu
        anchors.centerIn: parent
        shown: root.mode === "power"
        onCloseRequested: Panels.close()
    }

    AppLauncher {
        id: launcher
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        width: Theme.launcher.width
        shown: root.mode === "launcher"
        onCloseRequested: Panels.close()
    }

    WallpaperPicker {
        id: wallpaperPicker
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        width: Theme.picker.width
        shown: root.mode === "wallpaper"
        onCloseRequested: Panels.close()
    }

    ThemePicker {
        id: themePicker
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        width: Theme.themes.width
        shown: root.mode === "theme"
        onCloseRequested: Panels.close()
    }

    SettingsPanel {
        id: settingsPanel
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        width: Theme.settings.width
        shown: root.mode === "settings"
        onCloseRequested: Panels.close()
    }

    ScreenshotPanel {
        id: screenshotPanel
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        width: Theme.screenshot.width
        shown: root.mode === "screenshot"
        onCloseRequested: Panels.close()
    }

    TimerPanel {
        id: timerPanel
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        width: Theme.timer.width
        shown: root.mode === "timer"
        onCloseRequested: Panels.close()
    }

    CalendarPanel {
        id: calendarPanel
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        width: Theme.calendar.width
        shown: root.mode === "calendar"
        onCloseRequested: Panels.close()
    }

    Connections {
        target: Panels

        function onControlCenterRequested(screen: string) {
            if (screen === "" || screen === root.screenName)
                root.controlCenterOpen = true;
        }
    }

    // A panel replaces the control center rather than stacking over it. Closing one
    // goes straight back to the pill, never through the expanded view.
    onPanelChanged: {
        if (panel !== "") {
            controlCenterOpen = false;
            return;
        }
        pinned = false;
        collapseDelay.stop();
        hoverSuppressed = hovered;
    }

    ControlCenter {
        id: controlCenter
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        width: Theme.island.panelWidth
        height: implicitHeight
        shown: root.mode === "control"
        onCloseRequested: root.controlCenterOpen = false
    }
}
