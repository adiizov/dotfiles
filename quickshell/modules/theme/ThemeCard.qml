import QtQuick
import qs.config
import qs.components

// One theme in the theme panel, drawn in its own colors: its background, a short bar
// in its accent, and its name. The active theme is outlined in its accent; the keyboard
// selection gets a quiet outline. A wallpaper style whose colors aren't known yet shows
// as a faded, empty card.
MouseArea {
    id: root

    property string name
    // One palette (the color roles of Theme.colors), or null while it's being made.
    property var colors: null
    property bool active: false
    property bool selected: false

    readonly property bool ready: colors !== null

    implicitWidth: Theme.themes.cardWidth
    implicitHeight: Theme.themes.cardHeight
    enabled: ready
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    SmoothRectangle {
        anchors.fill: parent
        opacity: root.ready ? 1 : 0.4
        radius: Theme.themes.cardRadius
        color: {
            if (!root.ready)
                return Theme.colors.surface;
            return root.containsMouse ? root.colors.surfaceHover : root.colors.surface;
        }
        borderWidth: root.active || root.selected ? 2 : 1
        borderColor: {
            if (!root.ready)
                return Theme.colors.border;
            if (root.active)
                return root.colors.accent;
            return root.selected ? root.colors.subtext : Qt.alpha(root.colors.border, 0.6);
        }
        scale: root.pressed ? 0.97 : 1

        Behavior on scale {
            MotionAnimation {
                duration: Theme.motion.fast
            }
        }

        Column {
            anchors.centerIn: parent
            spacing: 8

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 40
                height: 6
                radius: height / 2
                color: root.ready ? root.colors.accent : Theme.colors.track
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.min(implicitWidth, root.width - 20)
                horizontalAlignment: Text.AlignHCenter
                text: root.name
                elide: Text.ElideRight
                color: {
                    if (!root.ready)
                        return Theme.colors.subtext;
                    return root.active ? root.colors.accent : root.colors.subtext;
                }
                font.family: Theme.fonts.sans
                font.pixelSize: Theme.fonts.px(12)
                font.weight: root.active ? Font.DemiBold : Font.Medium
            }
        }
    }
}
