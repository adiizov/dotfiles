import QtQuick
import qs.config
import qs.components

// One action in the power menu: an icon over a label on a rounded tile.
// The selected tile is filled with the accent color.
//
// Icons go in as children. Give them `color: tile.foreground` so they follow the tile's state.
MouseArea {
    id: root

    property string label
    property bool selected: false
    property bool available: true
    // Which Session action the tile runs: "lock", "suspend", "logOut", "reboot" or "powerOff".
    property string action

    default property alias icon: iconHolder.data
    readonly property color foreground: selected ? Theme.colors.accentText : Theme.colors.text

    implicitWidth: Theme.power.tileWidth
    implicitHeight: Theme.power.tileHeight
    enabled: available
    opacity: available ? 1 : 0.35
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    SmoothRectangle {
        anchors.fill: parent
        radius: Theme.power.tileRadius
        color: {
            if (root.selected)
                return Theme.colors.accent;
            return root.containsMouse ? Theme.colors.surfaceHover : Theme.colors.surface;
        }
        scale: root.pressed ? 0.96 : 1

        Behavior on color {
            ColorAnimation {
                duration: Theme.motion.fast
            }
        }

        Behavior on scale {
            MotionAnimation {
                duration: Theme.motion.fast
            }
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: 8

        Item {
            id: iconHolder
            anchors.horizontalCenter: parent.horizontalCenter
            width: childrenRect.width
            height: childrenRect.height
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.label
            color: root.foreground
            font.family: Theme.fonts.sans
            font.pixelSize: Theme.fonts.px(12)
            font.weight: Font.Medium
        }
    }
}
