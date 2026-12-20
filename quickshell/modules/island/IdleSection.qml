import QtQuick
import qs.config
import qs.services
import qs.components
import qs.components.icons

// Shown in place of the player when nothing is playing:
// a greeting for the time of day and a one-line summary of what's waiting.
Item {
    id: root

    readonly property bool daytime: Time.partOfDay === "morning" || Time.partOfDay === "afternoon"

    readonly property string greeting: {
        switch (Time.partOfDay) {
        case "morning":
            return "Good morning";
        case "afternoon":
            return "Good afternoon";
        case "evening":
            return "Good evening";
        default:
            return "Good night";
        }
    }

    // The most useful thing to know at a glance, in order of importance.
    readonly property string summary: {
        if (Notifications.peace)
            return "Peace is on";
        if (Notifications.count === 1)
            return "1 notification";
        if (Notifications.count > 1)
            return `${Notifications.count} notifications`;
        return "You're all caught up";
    }

    implicitHeight: badge.height

    // Same footprint as the cover art, so the island looks the same with or without music.
    SmoothRectangle {
        id: badge
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: 48
        height: 48
        radius: 12
        color: Theme.colors.surface

        SunIcon {
            anchors.centerIn: parent
            width: 22
            height: 22
            visible: root.daytime
            color: Theme.colors.accent
        }

        MoonIcon {
            anchors.centerIn: parent
            width: 18
            height: 18
            visible: !root.daytime
            color: Theme.colors.accent
        }
    }

    Column {
        anchors.left: badge.right
        anchors.leftMargin: 10
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Text {
            width: parent.width
            text: root.greeting
            elide: Text.ElideRight
            color: Theme.colors.text
            font.family: Theme.fonts.sans
            font.pixelSize: Theme.fonts.px(13)
            font.weight: Font.Medium
        }

        Row {
            width: parent.width
            spacing: 6

            // A small dot marks that something is waiting.
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 6
                height: 6
                radius: 3
                visible: Notifications.count > 0 && !Notifications.peace
                color: Theme.colors.accent
            }

            Text {
                width: parent.width - (x > 0 ? x : 0)
                text: root.summary
                elide: Text.ElideRight
                color: Theme.colors.subtext
                font.family: Theme.fonts.sans
                font.pixelSize: Theme.fonts.px(11)
            }
        }
    }
}
