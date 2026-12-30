import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications
import qs.config
import qs.components
import qs.components.icons

// A new notification, shown inside the island for a few seconds.
// - Clicking it runs the default action; the cross dismisses it. Either way it closes.
// - The app's other actions are buttons underneath; "Reply" opens a field when the app
//   takes inline replies (the island takes the keyboard while it's open).
// - Swiping it sideways dismisses it.
// - "+N" in the corner says how many more are waiting behind it.
Item {
    id: root

    property bool shown: false
    property Notification notification
    property int waiting: 0 // notifications queued behind this one

    // The reply field is open; the island gives it the keyboard.
    property bool replying: false

    signal closeRequested

    // What's on screen. It keeps the last notification while fading out,
    // so the text doesn't blank before the island has shrunk.
    property Notification displayed
    onNotificationChanged: {
        if (notification)
            displayed = notification;
        replying = false;
        replyInput.text = "";
        layer.x = 0;
    }

    readonly property bool critical: displayed?.urgency === NotificationUrgency.Critical
    readonly property string iconSource: {
        if (displayed?.image)
            return displayed.image;
        if (displayed?.appIcon)
            return Quickshell.iconPath(displayed.appIcon, true);
        return "";
    }
    readonly property var extraActions: (displayed?.actions ?? []).filter(a => a.identifier !== "default" && a.text !== "")
    readonly property bool canReply: displayed?.hasInlineReply ?? false
    readonly property bool hasButtons: extraActions.length > 0 || canReply

    implicitWidth: Theme.island.popupWidth
    implicitHeight: Math.max(avatar.height, content.implicitHeight) + 2 * Theme.island.padding + (hasButtons ? buttons.height + 10 : 0) + (replying ? replyBar.height + 10 : 0)
    opacity: shown ? 1 : 0
    visible: opacity > 0

    Behavior on opacity {
        MotionAnimation {
            duration: Theme.motion.fast
        }
    }

    onShownChanged: {
        if (!shown)
            replying = false;
    }

    onReplyingChanged: {
        if (replying)
            replyInput.forceActiveFocus();
    }

    function finish() {
        replying = false;
        closeRequested();
    }

    function sendReply() {
        if (replyInput.text.trim() === "")
            return;
        displayed?.sendInlineReply(replyInput.text);
        finish();
    }

    // Everything moves together when swiped.
    Item {
        id: layer
        width: parent.width
        height: parent.height
        opacity: 1 - Math.min(0.7, Math.abs(x) / width)

        Behavior on x {
            enabled: !swipe.drag.active
            MotionAnimation {
                duration: Theme.motion.fast
            }
        }

        MouseArea {
            id: swipe
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            drag.target: layer
            drag.axis: Drag.XAxis
            drag.threshold: 12
            onReleased: {
                if (Math.abs(layer.x) > Theme.island.swipeDistance) {
                    root.displayed?.dismiss();
                    root.finish();
                } else {
                    layer.x = 0;
                }
            }
            onClicked: {
                if (root.replying)
                    return;
                root.displayed?.actions.find(a => a.identifier === "default")?.invoke();
                root.displayed?.dismiss();
                root.finish();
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
            anchors.right: corner.left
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

        // Top right: how many are waiting, and the cross.
        Row {
            id: corner
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 10
            spacing: 4

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.waiting > 0
                width: waitingText.implicitWidth + 12
                height: 20
                radius: height / 2
                color: Theme.colors.surface

                Text {
                    id: waitingText
                    anchors.centerIn: parent
                    text: "+" + root.waiting
                    color: Theme.colors.subtext
                    font.family: Theme.fonts.mono
                    font.pixelSize: Theme.fonts.px(11)
                }
            }

            IconButton {
                size: 24
                onClicked: {
                    root.displayed?.dismiss();
                    root.finish();
                }

                CloseIcon {
                    width: 8
                    height: 8
                    color: Theme.colors.subtext
                }
            }
        }

        // The app's own actions, and Reply.
        Row {
            id: buttons
            visible: root.hasButtons
            anchors.left: content.left
            anchors.top: parent.top
            anchors.topMargin: Math.max(avatar.height, content.implicitHeight) + Theme.island.padding + 10
            spacing: 6

            Repeater {
                model: root.extraActions

                TextButton {
                    required property var modelData
                    text: modelData.text
                    onClicked: {
                        modelData.invoke();
                        if (!root.displayed?.resident)
                            root.displayed?.dismiss();
                        root.finish();
                    }
                }
            }

            TextButton {
                visible: root.canReply && !root.replying
                text: "Reply"
                primary: true
                onClicked: root.replying = true
            }
        }

        // The reply field: Enter sends, Escape closes the island.
        Rectangle {
            id: replyBar
            visible: root.replying
            anchors.left: content.left
            anchors.right: parent.right
            anchors.rightMargin: Theme.island.padding
            anchors.top: buttons.bottom
            anchors.topMargin: 10
            height: 34
            radius: height / 2
            color: Theme.colors.surface

            TextInput {
                id: replyInput
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.right: send.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.colors.text
                selectionColor: Theme.colors.accent
                selectedTextColor: Theme.colors.accentText
                font.family: Theme.fonts.sans
                font.pixelSize: Theme.fonts.px(13)
                clip: true
                Keys.onReturnPressed: root.sendReply()
                Keys.onEnterPressed: root.sendReply()

                Text {
                    anchors.fill: parent
                    verticalAlignment: Text.AlignVCenter
                    visible: replyInput.text === ""
                    text: root.displayed?.inlineReplyPlaceholder || "Reply…"
                    color: Theme.colors.subtext
                    font: replyInput.font
                }
            }

            TextButton {
                id: send
                anchors.right: parent.right
                anchors.rightMargin: 2
                anchors.verticalCenter: parent.verticalCenter
                height: 30
                text: "Send"
                primary: true
                enabled: replyInput.text.trim() !== ""
                onClicked: root.sendReply()
            }
        }
    }
}
