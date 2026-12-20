import QtQuick
import qs.config

// A few bars that bounce while `active` and rest flat otherwise.
// Purely decorative: heights are random, not driven by real audio levels.
Row {
    id: root

    property bool active: false
    property int barCount: 4
    property int barWidth: 3
    property int maxHeight: 14
    property color color: Theme.colors.accent

    spacing: 2
    height: maxHeight

    Repeater {
        model: root.barCount

        Rectangle {
            id: bar

            property real level: 0.3

            anchors.bottom: parent.bottom
            width: root.barWidth
            height: Math.max(width, root.maxHeight * level)
            radius: width / 2
            color: root.color

            Behavior on height {
                NumberAnimation {
                    duration: 180
                    easing.type: Easing.OutQuad
                }
            }

            Timer {
                running: root.active
                repeat: true
                // Slightly different tempo per bar so they don't move in lockstep.
                interval: 190 + index * 37
                onTriggered: bar.level = 0.25 + Math.random() * 0.75
                onRunningChanged: if (!running) bar.level = 0.3
            }
        }
    }
}
