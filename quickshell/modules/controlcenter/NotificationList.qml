import QtQuick
import qs.config
import qs.services

// "Notifications" header with "Clear all", then the cards, newest first.
// Scrolls once there are more cards than fit.
Item {
    id: root

    // Height it would take to show everything without scrolling.
    readonly property real naturalHeight: header.height + list.anchors.topMargin + Math.max(list.contentHeight, empty.implicitHeight)

    Item {
        id: header
        anchors.left: parent.left
        anchors.right: parent.right
        height: 20

        Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: "Notifications"
            color: Theme.colors.subtext
            font.family: Theme.fonts.sans
            font.pixelSize: Theme.fonts.px(12)
        }

        Text {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            visible: Notifications.count > 0
            text: "Clear all"
            color: Theme.colors.accent
            font.family: Theme.fonts.sans
            font.pixelSize: Theme.fonts.px(12)

            MouseArea {
                anchors.fill: parent
                anchors.margins: -6 // easier to hit than the bare text
                cursorShape: Qt.PointingHandCursor
                onClicked: Notifications.clearAll()
            }
        }
    }

    ListView {
        id: list
        anchors.top: header.bottom
        anchors.topMargin: 8
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        clip: true
        spacing: 8
        boundsBehavior: Flickable.StopAtBounds
        model: Notifications.list

        delegate: NotificationCard {
            required property var modelData
            width: ListView.view.width
            notification: modelData
        }
    }

    Text {
        id: empty
        anchors.top: header.bottom
        anchors.topMargin: 16
        anchors.horizontalCenter: parent.horizontalCenter
        visible: Notifications.count === 0
        bottomPadding: 8
        text: "You're all caught up"
        color: Theme.colors.muted
        font.family: Theme.fonts.sans
        font.pixelSize: Theme.fonts.px(12)
    }
}
