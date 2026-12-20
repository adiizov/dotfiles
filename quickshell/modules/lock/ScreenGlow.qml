import QtQuick
import qs.config

// A faint accent glow from the top of the screen, so a full-screen
// background isn't a flat slab. Used by the lock and login screens.
Rectangle {
    gradient: Gradient {
        GradientStop { position: 0; color: Qt.alpha(Theme.colors.accent, 0.10) }
        GradientStop { position: 0.6; color: "transparent" }
    }
}
