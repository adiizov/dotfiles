import QtQuick
import qs.config

// The island's own motion: a spring with a little overshoot, so every change of shape
// reads as one physical object settling, like the iPhone's island. Content inside still
// uses MotionAnimation; only the island's outline springs.
SpringAnimation {
    spring: Theme.motion.spring
    damping: Theme.motion.damping
    epsilon: 0.25
}
