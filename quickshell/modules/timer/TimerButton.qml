import QtQuick
import qs.config
import qs.components

// A round button in the timer panel: − and + on the surface, Start/Stop filled orange.
MouseArea {
    id: round

    property string glyph
    property bool filled: false

    width: 36
    height: 36
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        scale: round.pressed ? 0.92 : 1
        color: round.filled ? Theme.colors.warning : (round.containsMouse ? Theme.colors.surfaceHover : Theme.colors.surface)

        Behavior on scale {
            MotionAnimation {
                duration: Theme.motion.fast
            }
        }
    }

    Text {
        anchors.centerIn: parent
        text: round.glyph
        color: round.filled ? Theme.colors.island : Theme.colors.text
        font.family: Theme.fonts.mono
        font.pixelSize: round.filled ? 20 : 18
    }
}
