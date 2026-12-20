import QtQuick
import qs.config
import qs.services
import qs.components
import qs.components.icons

// The password prompt for a polkit request, laid out like the one in the reference video:
// a title line with a lock, polkit's message, the action id, the field and two buttons.
//
// It shows what is being asked for: polkit's own message and the action id.
// The id can't be faked by the requesting app, so it tells you what you're really
// approving. Enter authenticates; Escape, Cancel or clicking away cancels.
Item {
    id: root

    property bool shown: false

    readonly property var flow: Polkit.flow
    // False while polkit is checking a password we just sent.
    readonly property bool waitingForInput: flow?.isResponseRequired ?? false

    function authenticate() {
        if (!waitingForInput)
            return;
        Polkit.submit(password.text);
        password.text = "";
    }

    implicitHeight: content.implicitHeight + 2 * Theme.auth.padding

    opacity: shown ? 1 : 0
    visible: opacity > 0

    Behavior on opacity {
        MotionAnimation {
            duration: Theme.motion.fast
        }
    }

    onShownChanged: {
        password.text = "";
        if (shown)
            password.forceActiveFocus();
    }

    // A short shake when the password is wrong.
    Connections {
        target: root.flow

        function onAuthenticationFailed() {
            shake.restart();
        }
    }

    SequentialAnimation {
        id: shake
        loops: 1
        NumberAnimation { target: content; property: "x"; to: Theme.auth.padding - 8; duration: 50 }
        NumberAnimation { target: content; property: "x"; to: Theme.auth.padding + 8; duration: 70 }
        NumberAnimation { target: content; property: "x"; to: Theme.auth.padding - 4; duration: 60 }
        NumberAnimation { target: content; property: "x"; to: Theme.auth.padding; duration: 50 }
    }

    Column {
        id: content
        x: Theme.auth.padding
        y: Theme.auth.padding
        width: parent.width - 2 * Theme.auth.padding
        spacing: 12

        // Title line with a small lock, then polkit's message and the action id.
        Column {
            width: parent.width
            spacing: 4

            Row {
                spacing: 8

                LockIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 11
                    height: 13
                    color: Theme.colors.accent
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Authentication Required"
                    color: Theme.colors.text
                    font.family: Theme.fonts.sans
                    font.pixelSize: Theme.fonts.px(16)
                    font.weight: Font.Medium
                }
            }

            Text {
                width: parent.width
                topPadding: 2
                text: root.flow?.message ?? ""
                wrapMode: Text.Wrap
                maximumLineCount: 3
                elide: Text.ElideRight
                color: Theme.colors.text
                font.family: Theme.fonts.sans
                font.pixelSize: Theme.fonts.px(13)
            }

            // The action being authorized, as polkit names it.
            Text {
                width: parent.width
                text: root.flow?.actionId ?? ""
                elide: Text.ElideMiddle
                color: Theme.colors.subtext
                font.family: Theme.fonts.sans
                font.pixelSize: Theme.fonts.px(11)
            }
        }

        SmoothRectangle {
            width: parent.width
            height: 36
            radius: 10
            color: Theme.colors.surface
            borderWidth: 1
            borderColor: root.flow?.supplementaryIsError ? Theme.colors.critical : Theme.colors.border

            TextInput {
                id: password
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                verticalAlignment: TextInput.AlignVCenter
                echoMode: root.flow?.responseVisible ? TextInput.Normal : TextInput.Password
                passwordCharacter: "•"
                enabled: root.waitingForInput
                color: Theme.colors.text
                selectionColor: Theme.colors.accent
                selectedTextColor: Theme.colors.accentText
                font.family: Theme.fonts.sans
                font.pixelSize: Theme.fonts.px(13)
                clip: true

                Keys.onReturnPressed: root.authenticate()
                Keys.onEnterPressed: root.authenticate()
                Keys.onEscapePressed: Polkit.cancel()

                Text {
                    anchors.fill: parent
                    verticalAlignment: Text.AlignVCenter
                    visible: password.text === ""
                    text: root.waitingForInput ? (root.flow?.inputPrompt || "Password:") : "Checking…"
                    color: Theme.colors.subtext
                    font: password.font
                }
            }
        }

        // polkit's feedback, such as a failed attempt.
        Text {
            width: parent.width
            text: root.flow?.supplementaryMessage ?? ""
            visible: text !== ""
            wrapMode: Text.Wrap
            color: root.flow?.supplementaryIsError ? Theme.colors.critical : Theme.colors.subtext
            font.family: Theme.fonts.sans
            font.pixelSize: Theme.fonts.px(12)
        }

        Row {
            anchors.right: parent.right
            spacing: 8

            TextButton {
                text: "Cancel"
                onClicked: Polkit.cancel()
            }

            TextButton {
                text: "Authenticate"
                primary: true
                enabled: root.waitingForInput
                onClicked: root.authenticate()
            }
        }
    }
}
