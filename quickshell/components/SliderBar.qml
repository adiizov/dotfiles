import QtQuick
import qs.config

// A thick pill slider with an icon at its left end. Drag, click or scroll to change it.
// The fill never shrinks below the icon, so the icon always sits on accent.
//
// The slider doesn't store the value itself: it reports `moved(value)` and
// shows whatever `value` is bound to, so the service stays the source of truth.
MouseArea {
    id: root

    property real value: 0 // 0..1
    property real scrollStep: 0.05
    property bool available: true

    default property alias icon: iconHolder.data

    signal moved(real value)

    function moveTo(x: real) {
        moved(Math.max(0, Math.min(1, x / width)));
    }

    implicitHeight: Theme.controlCenter.sliderHeight
    enabled: available
    opacity: available ? 1 : 0.45
    cursorShape: Qt.PointingHandCursor

    onPressed: mouse => moveTo(mouse.x)
    onPositionChanged: mouse => moveTo(mouse.x)
    onWheel: wheel => moved(Math.max(0, Math.min(1, value + (wheel.angleDelta.y > 0 ? scrollStep : -scrollStep))))

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Theme.colors.surface
    }

    Rectangle {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: Math.max(height, root.width * root.value)
        radius: height / 2
        color: Theme.colors.accent

        // Follow the value smoothly, but stick to the pointer while dragging.
        Behavior on width {
            enabled: !root.pressed
            MotionAnimation {
                duration: Theme.motion.fast
            }
        }
    }

    Item {
        id: iconHolder
        anchors.left: parent.left
        anchors.leftMargin: (root.height - width) / 2
        anchors.verticalCenter: parent.verticalCenter
        width: childrenRect.width
        height: childrenRect.height
    }
}
