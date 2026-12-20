import QtQuick
import qs.config
import qs.components
import qs.services

// Chooses where the colors come from: "Auto" takes them from the wallpaper,
// each dot is a ready-made theme shown in its accent color. The active choice is ringed.
Row {
    id: root

    spacing: 8

    MouseArea {
        id: autoButton

        readonly property bool active: ColorScheme.mode === "auto"

        anchors.verticalCenter: parent.verticalCenter
        width: autoLabel.implicitWidth + 20
        height: 24
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: ColorScheme.setMode("auto")

        SmoothRectangle {
            anchors.fill: parent
            radius: height / 2
            color: autoButton.active ? Theme.colors.accent : autoButton.containsMouse ? Theme.colors.surfaceHover : Theme.colors.surface
        }

        Text {
            id: autoLabel
            anchors.centerIn: parent
            text: "Auto"
            color: autoButton.active ? Theme.colors.accentText : Theme.colors.text
            font.family: Theme.fonts.sans
            font.pixelSize: 12
            font.weight: Font.Medium
        }
    }

    Repeater {
        model: Palettes.presets

        MouseArea {
            id: dot

            required property var modelData
            readonly property bool active: ColorScheme.mode === modelData.name

            anchors.verticalCenter: parent.verticalCenter
            width: 24
            height: 24
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: ColorScheme.setMode(modelData.name)

            // Ring marking the active theme.
            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: "transparent"
                border.width: 2
                border.color: Theme.colors.text
                opacity: dot.active ? 1 : dot.containsMouse ? 0.4 : 0
            }

            Rectangle {
                anchors.centerIn: parent
                width: 16
                height: 16
                radius: width / 2
                color: dot.modelData.colors.accent
            }
        }
    }
}
