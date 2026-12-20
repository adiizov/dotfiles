import QtQuick
import qs.config

// A quick-settings tile: icon in a circle, a title and a state line.
// Filled with the accent color while `active`; dimmed and inert when not `available`.
//
// Icons go in as children. Give them `color: tile.foreground` so they follow the tile's state.
MouseArea {
    id: root

    property string title
    property string subtitle
    property bool active: false
    property bool available: true

    default property alias icon: iconHolder.data
    readonly property color foreground: active ? Theme.colors.accentText : Theme.colors.text

    implicitHeight: Theme.controlCenter.tileHeight
    enabled: available
    opacity: available ? 1 : 0.45
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    SmoothRectangle {
        anchors.fill: parent
        radius: 18
        color: {
            if (root.active)
                return Theme.colors.accent;
            return root.containsMouse ? Theme.colors.surfaceHover : Theme.colors.surface;
        }

        Behavior on color {
            ColorAnimation {
                duration: Theme.motion.fast
            }
        }
    }

    Rectangle {
        id: iconCircle
        anchors.left: parent.left
        anchors.leftMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        width: 36
        height: 36
        radius: width / 2
        color: root.active ? Qt.rgba(0, 0, 0, 0.12) : Theme.colors.surfaceHover

        Item {
            id: iconHolder
            anchors.centerIn: parent
            width: childrenRect.width
            height: childrenRect.height
        }
    }

    Column {
        anchors.left: iconCircle.right
        anchors.leftMargin: 10
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1

        Text {
            width: parent.width
            text: root.title
            elide: Text.ElideRight
            color: root.foreground
            font.family: Theme.fonts.sans
            font.pixelSize: Theme.fonts.px(14)
            font.weight: Font.Medium
        }

        Text {
            width: parent.width
            text: root.subtitle
            visible: text !== ""
            elide: Text.ElideRight
            color: root.foreground
            opacity: 0.75
            font.family: Theme.fonts.sans
            font.pixelSize: Theme.fonts.px(11)
        }
    }
}
