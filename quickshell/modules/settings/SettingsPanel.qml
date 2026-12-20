import QtQuick
import qs.config
import qs.components
import qs.services

// Settings panel (Super+Comma): the collapsed pill's height, the base font size, and
// shortcuts to the theme and wallpaper panels.
//
// Up/Down (or Tab) move between rows, Left/Right change a slider, Enter opens a link,
// Escape closes. Changes apply and save at once.
Item {
    id: root

    property bool shown: false
    property int selectedIndex: 0

    readonly property int rowCount: 4

    signal closeRequested

    function nudge(direction: int) {
        if (selectedIndex === 0)
            Settings.setBarHeight(Settings.barHeight + direction);
        else if (selectedIndex === 1)
            Settings.setFontSize(Settings.fontSize + direction);
    }

    function activate() {
        if (selectedIndex === 2)
            Panels.replace("theme");
        else if (selectedIndex === 3)
            Panels.replace("wallpaper");
    }

    implicitWidth: Theme.settings.width
    implicitHeight: 2 * Theme.settings.padding + content.implicitHeight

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

        Keys.onEscapePressed: root.closeRequested()
        Keys.onReturnPressed: root.activate()
        Keys.onEnterPressed: root.activate()
        Keys.onUpPressed: root.selectedIndex = (root.selectedIndex + root.rowCount - 1) % root.rowCount
        Keys.onDownPressed: root.selectedIndex = (root.selectedIndex + 1) % root.rowCount
        Keys.onTabPressed: root.selectedIndex = (root.selectedIndex + 1) % root.rowCount
        Keys.onBacktabPressed: root.selectedIndex = (root.selectedIndex + root.rowCount - 1) % root.rowCount
        Keys.onLeftPressed: root.nudge(-1)
        Keys.onRightPressed: root.nudge(1)
    }

    Column {
        id: content
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.settings.padding

        PanelHeader {
            width: parent.width
            title: "Settings"
        }

        SliderRow {
            label: "Bar height"
            icon: "↕"
            selected: root.selectedIndex === 0
            onGrabbed: root.selectedIndex = 0
            value: Settings.barHeight
            from: Settings.minBarHeight
            to: Settings.maxBarHeight
            onMoved: value => Settings.setBarHeight(value)
        }

        SliderRow {
            label: "Font size"
            icon: "Aa"
            selected: root.selectedIndex === 1
            onGrabbed: root.selectedIndex = 1
            value: Settings.fontSize
            from: Settings.minFontSize
            to: Settings.maxFontSize
            onMoved: value => Settings.setFontSize(value)
        }

        Item {
            width: parent.width
            height: 21

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 1
                color: Theme.colors.border
            }
        }

        LinkRow {
            label: "Theme"
            selected: root.selectedIndex === 2
            value: ColorScheme.modeName.toLowerCase()
            onClicked: {
                root.selectedIndex = 2;
                root.activate();
            }
        }

        LinkRow {
            label: "Wallpaper"
            selected: root.selectedIndex === 3
            value: "Choose…"
            onClicked: {
                root.selectedIndex = 3;
                root.activate();
            }
        }
    }

    // A label and its value over a pill slider. (Inline components can't see `root`,
    // so the selection comes in through `selected` and goes out through `grabbed`.)
    component SliderRow: Item {
        id: sliderRow

        property bool selected: false
        property string label
        property string icon // a glyph drawn at the slider's left end
        property int value
        property int from
        property int to

        signal moved(real value)
        signal grabbed

        width: parent.width
        height: Theme.settings.sliderRowHeight

        RowLabel {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.topMargin: 8
            text: sliderRow.label
            selected: sliderRow.selected
        }

        Text {
            anchors.right: parent.right
            anchors.rightMargin: 2
            anchors.top: parent.top
            anchors.topMargin: 8
            text: `${sliderRow.value} px`
            color: Theme.colors.text
            font.family: Theme.fonts.sans
            font.pixelSize: Theme.fonts.px(13)
            font.features: { "tnum": 1 }
        }

        // The same thick pill slider as volume and brightness in the control center.
        // It works in 0..1, so the value is mapped onto the row's range and back.
        SliderBar {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 4
            value: (sliderRow.value - sliderRow.from) / (sliderRow.to - sliderRow.from)
            scrollStep: 1 / (sliderRow.to - sliderRow.from)
            onPressed: sliderRow.grabbed()
            onMoved: fraction => sliderRow.moved(sliderRow.from + fraction * (sliderRow.to - sliderRow.from))

            Text {
                text: sliderRow.icon
                color: Theme.colors.accentText
                font.family: Theme.fonts.sans
                font.pixelSize: Theme.fonts.px(13)
                font.weight: Font.DemiBold
            }
        }
    }

    // A label on the left and a pill with the current value and an arrow on the right.
    component LinkRow: Item {
        id: linkRow

        property bool selected: false
        property string label
        property string value

        signal clicked

        width: parent.width
        height: Theme.settings.linkRowHeight

        RowLabel {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: linkRow.label
            selected: linkRow.selected
        }

        MouseArea {
            id: chip
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: chipContent.implicitWidth + 22
            implicitHeight: 28
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: linkRow.clicked()

            SmoothRectangle {
                anchors.fill: parent
                radius: height / 2
                color: chip.containsMouse || linkRow.selected ? Theme.colors.surfaceHover : Theme.colors.surface
                borderWidth: 1
                borderColor: linkRow.selected ? Theme.colors.accent : "transparent"
                scale: chip.pressed ? 0.96 : 1

                Behavior on scale {
                    MotionAnimation {
                        duration: Theme.motion.fast
                    }
                }
            }

            Row {
                id: chipContent
                anchors.centerIn: parent
                spacing: 6

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: linkRow.value
                    color: Theme.colors.text
                    font.family: Theme.fonts.sans
                    font.pixelSize: Theme.fonts.px(13)
                    font.weight: Font.Medium
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "→"
                    color: Theme.colors.subtext
                    font.family: Theme.fonts.sans
                    font.pixelSize: Theme.fonts.px(13)
                }
            }
        }
    }

    component RowLabel: Text {
        property bool selected: false

        leftPadding: 2
        color: selected ? Theme.colors.text : Theme.colors.subtext
        font.family: Theme.fonts.sans
        font.pixelSize: Theme.fonts.px(13)

        Behavior on color {
            ColorAnimation {
                duration: Theme.motion.fast
            }
        }
    }
}
