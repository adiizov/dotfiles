import QtQuick
import qs.config
import qs.services
import qs.components.icons

// The title row of an island panel: a back arrow and the title on the left, then on the
// right an optional quiet note and any controls given as children (`actions`).
// The arrow goes one step back (see Panels.back): Theme and Wallpaper to Settings,
// Settings to the control center, anything else closes.
Item {
    id: root

    property bool showBack: true
    property string title
    property string note
    default property alias actions: actionsRow.data

    implicitHeight: Theme.panel.headerHeight

    IconButton {
        id: back
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        visible: root.showBack
        size: 32
        onClicked: Panels.back()

        ArrowIcon {}
    }

    Text {
        anchors.left: root.showBack ? back.right : parent.left
        anchors.leftMargin: root.showBack ? 8 : 2
        anchors.verticalCenter: parent.verticalCenter
        text: root.title
        color: Theme.colors.text
        font.family: Theme.fonts.sans
        font.pixelSize: Theme.fonts.px(18)
        font.weight: Font.Medium
    }

    Row {
        id: actionsRow
        anchors.right: parent.right
        anchors.rightMargin: 2
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6
    }

    Text {
        anchors.right: actionsRow.left
        anchors.rightMargin: actionsRow.width > 0 ? 10 : 0
        anchors.verticalCenter: parent.verticalCenter
        visible: root.note !== ""
        text: root.note
        color: Theme.colors.subtext
        font.family: Theme.fonts.sans
        font.pixelSize: Theme.fonts.px(12)
    }
}
