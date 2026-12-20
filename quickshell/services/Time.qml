pragma Singleton

import QtQuick
import Quickshell

// Current time, formatted for display.
Singleton {
    readonly property string timeText: Qt.formatDateTime(clock.date, "HH:mm")
    readonly property string dateText: Qt.formatDateTime(clock.date, "ddd, MMM d")
    readonly property string longDateText: Qt.formatDateTime(clock.date, "dddd, MMMM d")

    readonly property int hour: clock.hours
    // "morning" (5–11), "afternoon" (12–16), "evening" (17–21) or "night".
    readonly property string partOfDay: {
        if (hour >= 5 && hour < 12)
            return "morning";
        if (hour >= 12 && hour < 17)
            return "afternoon";
        if (hour >= 17 && hour < 22)
            return "evening";
        return "night";
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
