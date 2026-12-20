import QtQuick
import Quickshell.Wayland
import qs.config
import qs.services

// What one monitor shows while the session is locked:
// the date and a large clock up top, the password field near the bottom.
WlSessionLockSurface {
    id: root

    color: Theme.colors.island

    LockBackground {
        anchors.fill: parent
    }

    // The clock and password field fade in after locking and out on unlock;
    // the background stays, matching the curtain (Curtain.qml).
    Item {
        anchors.fill: parent
        opacity: Lock.contentOpacity

        ClockFace {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: parent.height * 0.14
        }

        PasswordPill {
            id: password
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: parent.height * 0.16
            busy: Lock.checking
            errorText: Lock.message
            onSubmitted: text => Lock.tryUnlock(text)
        }
    }

    Connections {
        target: Lock

        function onFailed() {
            password.shake();
        }
    }
}
