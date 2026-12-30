pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

// Receives desktop notifications and keeps them until dismissed.
// "Peace" (do not disturb) only silences pop-ups; notifications are still kept here.
Singleton {
    id: root

    readonly property var list: server.trackedNotifications.values.slice().reverse() // newest first
    readonly property int count: list.length

    property alias peace: state.peace

    // Emitted for every new notification, so the island can pop it up.
    signal received(Notification notification)

    function clearAll() {
        // Copy first: dismissing removes items from the list we'd be iterating.
        for (const notification of server.trackedNotifications.values.slice())
            notification.dismiss();
    }

    PersistentProperties {
        id: state
        reloadableId: "notifications"

        property bool peace: false
    }

    NotificationServer {
        id: server

        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: false
        imageSupported: true
        actionsSupported: true
        inlineReplySupported: true
        persistenceSupported: true

        onNotification: notification => {
            notification.tracked = true;
            // Ones carried over from before a config reload were already shown.
            if (!notification.lastGeneration)
                root.received(notification);
        }
    }
}
