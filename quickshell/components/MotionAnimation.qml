import QtQuick
import qs.config

// The shell's standard animation. Using one curve everywhere makes all motion feel related.
NumberAnimation {
    duration: Theme.motion.duration
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Theme.motion.curve
}
