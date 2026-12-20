import QtQuick
import qs.config

// The title row of an island panel: a title on the left, then on the right an optional
// quiet note and any controls given as children (`actions`).
Item {
    id: root

    property string title
    property string note
    default property alias actions: actionsRow.data

    implicitHeight: Theme.panel.headerHeight

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 2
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
