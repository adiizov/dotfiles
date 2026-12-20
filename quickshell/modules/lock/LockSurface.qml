import QtQuick
import Quickshell.Wayland
import qs.config
import qs.services

// What one monitor shows while the session is locked:
// a large clock, the date and the password field, together in the middle.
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

        // The clock, the date and the password field in one cluster, a little above center.
        Column {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -parent.height * 0.03
            spacing: 36

            ClockFace {
                anchors.horizontalCenter: parent.horizontalCenter
            }

            PasswordPill {
                id: password
                anchors.horizontalCenter: parent.horizontalCenter
                busy: Lock.checking
                errorText: Lock.message
                onSubmitted: text => Lock.tryUnlock(text)
            }
        }
    }

    Connections {
        target: Lock

        function onFailed() {
            password.shake();
        }
    }
}
