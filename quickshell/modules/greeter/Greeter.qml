import QtQuick
import Quickshell
import Quickshell.Services.Greetd
import qs.config
import qs.components
import qs.modules.lock

// The login screen shown by greetd at boot. It looks like the lock screen:
// date and clock up top, the user and a password field near the bottom.
//
// Logging in is a short conversation with greetd: open a session for the user,
// answer its password question, then start Hyprland once it says we're ready.
Item {
    id: root

    // The session to start after a successful login: Hyprland, as in
    // /usr/share/wayland-sessions/hyprland.desktop, started through a small script that keeps
    // the switch from this screen to the desktop free of console text.
    readonly property list<string> sessionCommand: [Qt.resolvedUrl("../../scripts/start-session.sh").toString().replace("file://", "")]

    property string errorText: ""
    // Kept only until greetd asks for it, then cleared.
    property string pendingPassword: ""
    readonly property bool busy: Greetd.state !== GreetdState.Inactive

    function logIn(password: string) {
        errorText = "";
        pendingPassword = password;
        Greetd.createSession(user.text.trim());
    }

    function fail(message: string) {
        pendingPassword = "";
        errorText = message;
        password.shake();
        password.focusInput();
    }

    Component.onCompleted: password.focusInput()

    Connections {
        target: Greetd

        function onAuthMessage(message, error, responseRequired, echoResponse) {
            if (error) {
                root.errorText = message;
                return;
            }
            // The password question; anything else (info lines) needs no answer.
            if (responseRequired) {
                Greetd.respond(root.pendingPassword);
                root.pendingPassword = "";
            }
        }

        function onReadyToLaunch() {
            Greetd.launch(root.sessionCommand);
        }

        function onAuthFailure(message) {
            root.fail("Wrong password");
        }

        function onError(error) {
            Greetd.cancelSession();
            root.fail(error);
        }
    }

    ScreenGlow {
        anchors.fill: parent
    }

    ClockFace {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: parent.height * 0.14
    }

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: parent.height * 0.16
        spacing: 18

        // The user: a letter avatar over the name. The name can be edited to log in as someone else.
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 10

            SmoothRectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 64
                height: 64
                radius: width / 2
                color: Theme.colors.accent

                Text {
                    anchors.centerIn: parent
                    text: user.text.charAt(0).toUpperCase()
                    color: Theme.colors.accentText
                    font.family: Theme.fonts.sans
                    font.pixelSize: Theme.fonts.px(26)
                    font.weight: Font.DemiBold
                }
            }

            TextInput {
                id: user
                anchors.horizontalCenter: parent.horizontalCenter
                width: 240
                horizontalAlignment: TextInput.AlignHCenter
                text: Quickshell.env("QS_GREETER_USER") ?? ""
                enabled: !root.busy
                color: Theme.colors.text
                font.family: Theme.fonts.sans
                font.pixelSize: Theme.fonts.px(17)
                font.weight: Font.Medium
                KeyNavigation.tab: password
                onAccepted: password.focusInput()
            }
        }

        PasswordPill {
            id: password
            anchors.horizontalCenter: parent.horizontalCenter
            busy: root.busy
            errorText: root.errorText
            onSubmitted: text => root.logIn(text)
        }
    }
}
