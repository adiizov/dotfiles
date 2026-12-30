import QtQuick
import qs.config
import qs.services
import qs.components
import qs.components.icons

// The current flash (see services/Activities.qml), in one of two shapes:
// - a level: icon, a bar and the percentage (volume, brightness);
// - a message: an icon, a big glyph or a picture, then a title and a subtitle.
// It keeps the last flash on screen while fading out, so nothing blanks before the
// island has shrunk.
Item {
    id: root

    property bool shown: false

    property var displayed: null
    readonly property var live: Activities.current
    onLiveChanged: {
        if (live)
            displayed = live;
    }

    readonly property bool isLevel: (displayed?.level ?? -1) >= 0
    readonly property bool hasImage: (displayed?.image ?? "") !== ""
    readonly property bool critical: displayed?.critical ?? false
    readonly property var buttons: displayed?.buttons ?? []
    readonly property color tone: critical ? Theme.colors.critical : Theme.colors.accent

    implicitWidth: isLevel ? Theme.island.flashWidth : Math.min(Theme.island.flashMaxWidth, Math.max(Theme.island.flashMinWidth, Math.max(titleText.implicitWidth, subText.implicitWidth) + slot.width + (slot.width > 0 ? 12 : 0) + 2 * Theme.island.padding + (buttonRow.visible ? buttonRow.implicitWidth + 12 : 0)))
    implicitHeight: isLevel ? Theme.island.osdHeight : (hasImage || (displayed?.subtitle ?? "") !== "" ? Theme.island.flashHeight : Theme.island.osdHeight)

    opacity: shown ? 1 : 0
    visible: opacity > 0

    Behavior on opacity {
        MotionAnimation {
            duration: Theme.motion.fast
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: root.displayed?.action ? Qt.PointingHandCursor : Qt.ArrowCursor
        enabled: root.shown
        onContainsMouseChanged: Activities.hold(containsMouse)
        onClicked: Activities.activate()
    }

    // --- Icon slot: a picture, a glyph, or a named icon ---

    Item {
        id: slot
        anchors.left: parent.left
        anchors.leftMargin: root.hasImage ? 8 : Theme.island.padding
        anchors.verticalCenter: parent.verticalCenter
        width: root.hasImage ? 64 : (glyph.visible ? Math.max(22, glyph.implicitWidth) : (icon !== "" ? 18 : 0))
        height: root.hasImage ? 40 : 18

        SmoothClippingRectangle {
            anchors.fill: parent
            visible: root.hasImage
            radius: 10
            color: Theme.colors.surface

            Image {
                anchors.fill: parent
                source: root.hasImage ? root.displayed.image : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                sourceSize: Qt.size(width * 2, height * 2)
            }
        }

        Text {
            id: glyph
            anchors.centerIn: parent
            visible: !root.hasImage && (root.displayed?.glyph ?? "") !== ""
            text: root.displayed?.glyph ?? ""
            color: root.tone
            font.family: Theme.fonts.mono
            font.pixelSize: Theme.fonts.px(15)
            font.weight: Font.Bold
        }

        readonly property string icon: root.hasImage || glyph.visible ? "" : (root.displayed?.icon ?? "")

        SpeakerIcon {
            anchors.centerIn: parent
            visible: slot.icon === "volume"
            volume: root.displayed?.level ?? 0
            muted: root.displayed?.muted ?? false
            color: root.tone
        }

        SunIcon {
            anchors.centerIn: parent
            visible: slot.icon === "brightness"
            level: root.displayed?.level ?? 1
            color: root.tone
        }

        MicIcon {
            anchors.centerIn: parent
            visible: slot.icon === "mic"
            color: Theme.colors.warning
        }

        BluetoothIcon {
            anchors.centerIn: parent
            visible: slot.icon === "bluetooth"
            color: root.tone
        }

        // Everything else comes from the Nerd Font.
        Text {
            anchors.centerIn: parent
            readonly property var glyphs: ({
                    "timer": "󰔛",
                    "screen": "󰹑",
                    "camera": "󰄀"
                })
            visible: glyphs[slot.icon] !== undefined
            text: glyphs[slot.icon] ?? ""
            color: slot.icon === "screen" ? Theme.colors.critical : root.tone
            font.family: Theme.fonts.mono
            font.pixelSize: 18
        }
    }

    // --- Level ---

    Rectangle {
        id: track
        visible: root.isLevel
        anchors.left: slot.right
        anchors.leftMargin: 10
        anchors.right: percent.left
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        height: 6
        radius: height / 2
        color: Theme.colors.track

        Rectangle {
            width: parent.width * Math.min(1, root.displayed?.level ?? 0)
            height: parent.height
            radius: parent.radius
            color: root.displayed?.muted ? Theme.colors.muted : Theme.colors.accent

            Behavior on width {
                MotionAnimation {
                    duration: Theme.motion.fast
                }
            }
        }
    }

    Text {
        id: percent
        visible: root.isLevel
        anchors.right: parent.right
        anchors.rightMargin: Theme.island.padding
        anchors.verticalCenter: parent.verticalCenter
        width: 30
        horizontalAlignment: Text.AlignRight
        text: root.displayed?.muted ? "—" : Math.round((root.displayed?.level ?? 0) * 100)
        color: Theme.colors.text
        font.family: Theme.fonts.mono
        font.pixelSize: Theme.fonts.px(13)
        font.weight: Font.Medium
    }

    // --- Message ---

    Column {
        id: message
        visible: !root.isLevel
        anchors.left: slot.right
        anchors.leftMargin: slot.width > 0 ? 12 : 0
        anchors.right: buttonRow.visible ? buttonRow.left : parent.right
        anchors.rightMargin: Theme.island.padding
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1

        Text {
            id: titleText
            width: parent.width
            text: root.displayed?.title ?? ""
            elide: Text.ElideRight
            color: root.critical ? Theme.colors.critical : Theme.colors.text
            font.family: Theme.fonts.sans
            font.pixelSize: Theme.fonts.px(13)
            font.weight: Font.Medium
        }

        Text {
            id: subText
            width: parent.width
            text: root.displayed?.subtitle ?? ""
            visible: text !== ""
            elide: Text.ElideRight
            color: Theme.colors.subtext
            font.family: Theme.fonts.sans
            font.pixelSize: Theme.fonts.px(11)
        }
    }

    Row {
        id: buttonRow
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        visible: !root.isLevel && root.buttons.length > 0
        spacing: 4

        Repeater {
            model: root.buttons

            TextButton {
                required property var modelData
                required property int index
                height: 28
                text: modelData.text
                onClicked: Activities.press(index)
            }
        }
    }
}
