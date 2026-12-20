import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications
import qs.config
import qs.components
import qs.components.icons

// A new notification, shown inside the island for a few seconds.
// Clicking it runs the default action; the cross dismisses it. Either way it closes.
Item {
    id: root

    property bool shown: false
    property Notification notification

    signal closeRequested

    // What's on screen. It keeps the last notification while fading out,
    // so the text doesn't blank before the island has shrunk.
    property Notification displayed
    onNotificationChanged: {
        if (notification)
            displayed = notification;
    }

    readonly property bool critical: displayed?.urgency === NotificationUrgency.Critical
    readonly property string iconSource: {
        if (displayed?.image)
            return displayed.image;
        if (displayed?.appIcon)
            return Quickshell.iconPath(displayed.appIcon, true);
        return "";
    }

    implicitWidth: Theme.island.popupWidth
    implicitHeight: Math.max(avatar.height, content.implicitHeight) + 2 * Theme.island.padding
    opacity: shown ? 1 : 0
    visible: opacity > 0

    Behavior on opacity {
        MotionAnimation {
            duration: Theme.motion.fast
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            root.displayed?.actions.find(a => a.identifier === "default")?.invoke();
            root.displayed?.dismiss();
            root.closeRequested();
        }
    }

    // App icon, or the first letter of the app's name when there's no icon.
    ClippingRectangle {
        id: avatar
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: Theme.island.padding
        width: 36
        height: 36
        radius: width / 2
        color: root.critical ? Theme.colors.critical : Theme.colors.accent

        Text {
            anchors.centerIn: parent
            visible: icon.status !== Image.Ready
            text: (root.displayed?.appName || "?").charAt(0).toUpperCase()
            color: Theme.colors.accentText
            font.family: Theme.fonts.sans
            font.pixelSize: Theme.fonts.px(15)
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
        anchors.topMargin: Theme.island.padding
        spacing: 2

        Text {
            width: parent.width
            text: root.displayed?.appName ?? ""
            visible: text !== ""
            elide: Text.ElideRight
            color: root.critical ? Theme.colors.critical : Theme.colors.subtext
            font.family: Theme.fonts.sans
            font.pixelSize: Theme.fonts.px(11)
        }

        Text {
            width: parent.width
            text: root.displayed?.summary ?? ""
            elide: Text.ElideRight
            color: Theme.colors.text
            font.family: Theme.fonts.sans
            font.pixelSize: Theme.fonts.px(13)
            font.weight: Font.Medium
        }

        Text {
            width: parent.width
            text: root.displayed?.body ?? ""
            visible: text !== ""
            wrapMode: Text.Wrap
            maximumLineCount: 2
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
        anchors.margins: 10
        size: 24
        onClicked: {
            root.displayed?.dismiss();
            root.closeRequested();
        }

        CloseIcon {
            width: 8
            height: 8
            color: Theme.colors.subtext
        }
    }
}
