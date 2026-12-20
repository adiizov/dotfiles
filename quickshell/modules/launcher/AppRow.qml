import QtQuick
import Quickshell
import qs.config
import qs.components

// One app in the launcher list: its icon on a small tile, name and description.
// The selected row is highlighted and marked with an accent bar on its left edge;
// the pointer only adds a lighter hover.
MouseArea {
    id: root

    required property DesktopEntry entry
    property bool selected: false

    implicitHeight: Theme.launcher.rowHeight
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    SmoothRectangle {
        anchors.fill: parent
        radius: Theme.launcher.rowRadius
        color: Theme.colors.surfaceHover
        opacity: root.selected ? 1 : root.containsMouse ? 0.5 : 0

        Behavior on opacity {
            MotionAnimation {
                duration: Theme.motion.fast
            }
        }
    }

    // Accent bar marking the selected row.
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 3
        anchors.verticalCenter: parent.verticalCenter
        width: 3
        height: root.selected ? parent.height * 0.5 : 0
        radius: width / 2
        color: Theme.colors.accent

        Behavior on height {
            MotionAnimation {
                duration: Theme.motion.fast
            }
        }
    }

    SmoothRectangle {
        id: icon
        anchors.left: parent.left
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        width: 36
        height: 36
        radius: 10
        color: Theme.colors.surface

        // The first letter of the name, for apps whose icon isn't in the theme.
        SmoothRectangle {
            anchors.fill: parent
            visible: image.status !== Image.Ready
            radius: parent.radius
            color: Theme.colors.accent

            Text {
                anchors.centerIn: parent
                text: root.entry.name.charAt(0).toUpperCase()
                color: Theme.colors.accentText
                font.family: Theme.fonts.sans
                font.pixelSize: Theme.fonts.px(14)
                font.weight: Font.DemiBold
            }
        }

        Image {
            id: image
            anchors.centerIn: parent
            width: 24
            height: 24
            source: Quickshell.iconPath(root.entry.icon, true) // empty when the theme lacks it
            sourceSize: Qt.size(width * 2, height * 2)
            asynchronous: true
        }
    }

    Column {
        anchors.left: icon.right
        anchors.leftMargin: 12
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1

        Text {
            width: parent.width
            text: root.entry.name
            elide: Text.ElideRight
            color: Theme.colors.text
            font.family: Theme.fonts.sans
            font.pixelSize: Theme.fonts.px(14)
            font.weight: Font.Medium
        }

        Text {
            width: parent.width
            text: root.entry.comment || root.entry.genericName
            visible: text !== ""
            elide: Text.ElideRight
            color: Theme.colors.subtext
            font.family: Theme.fonts.sans
            font.pixelSize: Theme.fonts.px(11)
        }
    }
}
