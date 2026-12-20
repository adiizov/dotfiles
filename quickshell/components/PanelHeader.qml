import QtQuick
import qs.config

// The title row of an island panel: a title on the left and an optional quiet note on the right.
Item {
    id: root

    property string title
    property string note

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

    Text {
        anchors.right: parent.right
        anchors.rightMargin: 2
        anchors.verticalCenter: parent.verticalCenter
        visible: root.note !== ""
        text: root.note
        color: Theme.colors.subtext
        font.family: Theme.fonts.sans
        font.pixelSize: Theme.fonts.px(12)
    }
}
