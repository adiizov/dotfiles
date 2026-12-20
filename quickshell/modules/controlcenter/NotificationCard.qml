import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications
import qs.config
import qs.components
import qs.components.icons

// One notification: app icon (or a letter avatar), app name, summary, body and a close button.
// Clicking the card runs the notification's default action, if it has one, and dismisses it.
SmoothRectangle {
    id: root

    required property Notification notification

    readonly property bool critical: notification.urgency === NotificationUrgency.Critical
    readonly property string iconSource: {
        if (notification.image !== "")
            return notification.image;
        if (notification.appIcon !== "")
            return Quickshell.iconPath(notification.appIcon, true);
        return "";
    }

    implicitHeight: content.implicitHeight + 2 * 14
    radius: 16
    color: hover.hovered ? Theme.colors.surfaceHover : Theme.colors.surface
    borderWidth: critical ? 1 : 0
    borderColor: Theme.colors.critical

    HoverHandler {
        id: hover
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            root.notification.actions.find(a => a.identifier === "default")?.invoke();
            root.notification.dismiss();
        }
    }

    // App icon, or the first letter of the app's name when there's no icon.
    ClippingRectangle {
        id: avatar
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: 14
        width: 28
        height: 28
        radius: width / 2
        color: root.critical ? Theme.colors.critical : Theme.colors.accent

        Text {
            anchors.centerIn: parent
            visible: icon.status !== Image.Ready
            text: (root.notification.appName || "?").charAt(0).toUpperCase()
            color: Theme.colors.accentText
            font.family: Theme.fonts.sans
            font.pixelSize: Theme.fonts.px(13)
            font.weight: Font.DemiBold
        }

        Image {
            id: icon
            anchors.fill: parent
            source: root.iconSource
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            sourceSize: Qt.size(width * 2, height * 2)
        }
    }

    Column {
        id: content
        anchors.left: avatar.right
        anchors.leftMargin: 12
        anchors.right: close.left
        anchors.rightMargin: 8
        anchors.top: parent.top
        anchors.topMargin: 14
        spacing: 2

        Text {
            width: parent.width
            text: root.notification.appName
            visible: text !== ""
            elide: Text.ElideRight
            color: Theme.colors.subtext
            font.family: Theme.fonts.sans
            font.pixelSize: Theme.fonts.px(11)
        }

        Text {
            width: parent.width
            text: root.notification.summary
            elide: Text.ElideRight
            color: Theme.colors.text
            font.family: Theme.fonts.sans
            font.pixelSize: Theme.fonts.px(13)
            font.weight: Font.Medium
        }

        Text {
            width: parent.width
            topPadding: 4
            text: root.notification.body
            visible: text !== ""
            wrapMode: Text.Wrap
            maximumLineCount: 3
            elide: Text.ElideRight
            color: Theme.colors.subtext
            font.family: Theme.fonts.sans
            font.pixelSize: Theme.fonts.px(12)
        }
    }

    IconButton {
        id: close
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 8
        size: 24
        onClicked: root.notification.dismiss()

        CloseIcon {
            width: 8
            height: 8
            color: Theme.colors.subtext
        }
    }
}
