import QtQuick
import qs.config

// Wired network: one node branching to two, drawn from plain rectangles.
Item {
    id: root

    property color color: Theme.colors.text

    readonly property real node: 5
    readonly property real line: 1.6

    implicitWidth: 16
    implicitHeight: 14

    component Node: Rectangle {
        width: root.node
        height: root.node
        radius: 1.5
        color: root.color
    }

    component Line: Rectangle {
        color: root.color
    }

    Node {
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
    }

    // Trunk down from the top node.
    Line {
        x: (root.width - root.line) / 2
        y: root.node
        width: root.line
        height: (root.height - 2 * root.node) / 2
    }

    // Crossbar joining the two branches.
    Line {
        x: root.node / 2 - root.line / 2
        y: root.height / 2 - root.line / 2
        width: root.width - root.node + root.line
        height: root.line
    }

    // Branches down to the bottom nodes.
    Line {
        x: root.node / 2 - root.line / 2
        y: root.height / 2
        width: root.line
        height: root.height / 2 - root.node
    }

    Line {
        x: root.width - root.node / 2 - root.line / 2
        y: root.height / 2
        width: root.line
        height: root.height / 2 - root.node
    }

    Node {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
    }

    Node {
        anchors.bottom: parent.bottom
        anchors.right: parent.right
    }
}
