import QtQuick
import qs.config
import qs.services
import qs.components

// The screenshot picker: Area, Window or Screen, a delay, and whether to keep the file or
// only copy it. Left/Right (or 1, 2, 3) pick, Enter takes it, Escape closes.
// Opened with Print or `qs ipc call screenshot panel`.
Item {
    id: root

    property bool shown: false
    property int selectedIndex: 0

    signal closeRequested

    readonly property var choices: [
        {
            mode: "area",
            label: "Area",
            glyph: "󰆞"
        },
        {
            mode: "window",
            label: "Window",
            glyph: "󰖯"
        },
        {
            mode: "screen",
            label: "Screen",
            glyph: "󰍹"
        }
    ]
    readonly property var delays: [0, 3, 5]

    function take(index: int) {
        Screenshot.capture(choices[index].mode);
    }

    implicitWidth: Theme.screenshot.width
    implicitHeight: 2 * Theme.screenshot.padding + column.implicitHeight

    opacity: shown ? 1 : 0
    visible: opacity > 0

    Behavior on opacity {
        MotionAnimation {
            duration: Theme.motion.fast
        }
    }

    onShownChanged: {
        if (shown)
            keys.forceActiveFocus();
    }

    Item {
        id: keys
        focus: true
        Keys.onLeftPressed: root.selectedIndex = (root.selectedIndex + 2) % 3
        Keys.onRightPressed: root.selectedIndex = (root.selectedIndex + 1) % 3
        Keys.onTabPressed: root.selectedIndex = (root.selectedIndex + 1) % 3
        Keys.onReturnPressed: root.take(root.selectedIndex)
        Keys.onEnterPressed: root.take(root.selectedIndex)
        Keys.onPressed: event => {
            if (event.key >= Qt.Key_1 && event.key <= Qt.Key_3)
                root.take(event.key - Qt.Key_1);
        }
    }

    Column {
        id: column
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: Theme.screenshot.padding
        spacing: 12

        PanelHeader {
            width: parent.width
            title: "Screenshot"
        }

        Row {
            width: parent.width
            spacing: 8

            Repeater {
                model: root.choices

                MouseArea {
                    id: tile

                    required property var modelData
                    required property int index
                    readonly property bool selected: root.selectedIndex === index

                    width: (parent.width - 16) / 3
                    height: Theme.screenshot.tileHeight
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onContainsMouseChanged: {
                        if (containsMouse)
                            root.selectedIndex = index;
                    }
                    onClicked: root.take(index)

                    SmoothRectangle {
                        anchors.fill: parent
                        radius: 18
                        color: tile.selected ? Theme.colors.accent : Theme.colors.surface
                        scale: tile.pressed ? 0.96 : 1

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
                        spacing: 4

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: tile.modelData.glyph
                            color: tile.selected ? Theme.colors.accentText : Theme.colors.text
                            font.family: Theme.fonts.mono
                            font.pixelSize: 26
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: tile.modelData.label
                            color: tile.selected ? Theme.colors.accentText : Theme.colors.text
                            font.family: Theme.fonts.sans
                            font.pixelSize: Theme.fonts.px(13)
                        }
                    }
                }
            }
        }

        // Delay on the left, "Clipboard only" on the right.
        Item {
            width: parent.width
            height: 30

            Row {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Delay"
                    color: Theme.colors.subtext
                    font.family: Theme.fonts.sans
                    font.pixelSize: Theme.fonts.px(12)
                    rightPadding: 4
                }

                Repeater {
                    model: root.delays

                    TextButton {
                        required property int modelData
                        text: modelData === 0 ? "None" : modelData + " s"
                        primary: Screenshot.delay === modelData
                        onClicked: Screenshot.delay = modelData
                    }
                }
            }

            TextButton {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: "Clipboard only"
                primary: Screenshot.clipboardOnly
                onClicked: Screenshot.clipboardOnly = !Screenshot.clipboardOnly
            }
        }
    }
}
