pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import qs.components
import qs.config

// Screen lock state and password checking.
//
// The lock screen itself (modules/lock) only draws; this decides when the session is
// locked and asks PAM, the same system that checks your login password, whether the
// password is right. One PAM conversation is shared by every monitor's lock surface.
//
// Hyprland draws plain black behind a lock screen, never the desktop, so locking and
// unlocking would be hard cuts. A curtain (modules/lock/Curtain.qml) that looks exactly
// like the lock screen's background softens both:
//   locking:   the curtain fades in over the desktop, then the real lock takes its place;
//   unlocking: the clock and password fade out, the curtain takes the lock's place,
//              then fades out to reveal the desktop.
//
// If Quickshell crashes while locked, Hyprland keeps the screen covered. The lock is
// remembered in a runtime file, so restarting Quickshell (from a TTY: `qs -d`) brings
// the lock screen back instead of leaving the session open.
Singleton {
    id: root

    property bool locked: false
    // How visible the curtain over the desktop is, 0 to 1.
    property real curtainOpacity: 0
    // The curtain fades slowly and evenly, unlike the shell's usual snappy curve, so the
    // desktop is seen to appear rather than just pop in.
    readonly property int curtainDuration: 600
    // How visible the lock screen's clock and password field are, 0 to 1.
    property real contentOpacity: 0
    // The last thing PAM had to say that the user should see, such as a wrong password.
    property string message: ""
    // True while PAM is checking a password we sent.
    readonly property bool checking: pam.active && !pam.responseRequired

    // Kept only until PAM asks for it, then cleared.
    property string pendingPassword: ""

    signal failed

    function lock() {
        if (locked || locking.running)
            return;
        message = "";
        locking.start();
    }

    // Fades the lock screen away to the desktop. Called once the password is accepted.
    function unlock() {
        if (locked)
            unlocking.start();
    }

    // Locks without the curtain, for when there is no desktop to hide yet (at login).
    function lockNow() {
        locked = true;
        showContent.start();
    }

    function tryUnlock(password: string) {
        if (password === "" || checking)
            return;
        message = "";
        pendingPassword = password;
        if (pam.active && pam.responseRequired)
            answer();
        else if (!pam.active)
            pam.start();
    }

    function answer() {
        pam.respond(pendingPassword);
        pendingPassword = "";
    }

    onLockedChanged: {
        if (locked)
            lockFile.setText("locked");
        else
            Quickshell.execDetached(["rm", "-f", lockFile.path]);
    }

    PamContext {
        id: pam
        config: "login"

        onResponseRequiredChanged: {
            if (responseRequired && root.pendingPassword !== "")
                root.answer();
        }

        onPamMessage: {
            if (messageIsError)
                root.message = message;
        }

        onCompleted: result => {
            root.pendingPassword = "";
            if (result === PamResult.Success) {
                root.unlock();
                return;
            }
            if (result === PamResult.MaxTries)
                root.message = "Too many attempts, try again later";
            else if (root.message === "")
                root.message = "Wrong password";
            root.failed();
        }

        onError: error => {
            root.pendingPassword = "";
            root.message = "Couldn't check the password";
            root.failed();
        }
    }

    // Survives a crash, not a reboot: XDG_RUNTIME_DIR is cleared at logout.
    FileView {
        id: lockFile
        path: `${Quickshell.env("XDG_RUNTIME_DIR")}/quickshell-locked`
        printErrors: false
        onLoaded: root.lockNow() // the file exists: we were locked when Quickshell went down, or just logged in
    }

    SequentialAnimation {
        id: locking

        NumberAnimation { target: root; property: "curtainOpacity"; to: 1; duration: root.curtainDuration; easing.type: Easing.InOutCubic }
        ScriptAction { script: root.lockNow() }
        // Give the lock screen time to appear before the curtain goes.
        PauseAnimation { duration: 300 }
        PropertyAction { target: root; property: "curtainOpacity"; value: 0 }
    }

    MotionAnimation {
        id: showContent
        target: root
        property: "contentOpacity"
        from: 0
        to: 1
    }

    SequentialAnimation {
        id: unlocking

        MotionAnimation { target: root; property: "contentOpacity"; to: 0; duration: Theme.motion.fast }
        PropertyAction { target: root; property: "curtainOpacity"; value: 1 }
        // Give the curtain a frame or two to appear before the lock screen goes.
        PauseAnimation { duration: 80 }
        PropertyAction { target: root; property: "locked"; value: false }
        NumberAnimation { target: root; property: "curtainOpacity"; to: 0; duration: root.curtainDuration; easing.type: Easing.InOutCubic }
    }

    IpcHandler {
        target: "lock"

        function lock(): void {
            root.lock();
        }
    }
}
