import QtQuick
import qs.config
import qs.components
import qs.components.icons

// A pill-shaped password field with a lock icon, plus a line for errors under it.
// It reports the typed password through `submitted` and clears itself;
// call `shake()` when the password turns out to be wrong.
Column {
    id: root

    property bool busy: false // disables typing while the password is being checked
    property string errorText: ""

    signal submitted(string password)

    function shake() {
        shakeAnimation.restart();
    }

    function focusInput() {
        input.forceActiveFocus();
    }

    spacing: 12

    SmoothRectangle {
        id: field
        anchors.horizontalCenter: parent.horizontalCenter
        width: 300
        height: 46
        radius: height / 2
        color: Theme.colors.surface
        borderWidth: 1
        borderColor: root.errorText !== "" ? Theme.colors.critical : Theme.colors.border

        LockIcon {
            id: lockIcon
            anchors.left: parent.left
            anchors.leftMargin: 18
            anchors.verticalCenter: parent.verticalCenter
            width: 12
            height: 14
            color: Theme.colors.accent
        }

        TextInput {
            id: input
            anchors.left: lockIcon.right
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 18
            anchors.verticalCenter: parent.verticalCenter
            focus: true
            echoMode: TextInput.Password
            passwordCharacter: "•"
            enabled: !root.busy
            color: Theme.colors.text
            font.family: Theme.fonts.sans
            font.pixelSize: 15
            clip: true

            onAccepted: {
                if (text === "")
                    return;
                root.submitted(text);
                text = "";
            }

            Text {
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                visible: input.text === ""
                text: root.busy ? "Checking…" : "Enter password"
                color: Theme.colors.subtext
                font: input.font
            }
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.errorText
        opacity: text !== "" ? 1 : 0
        color: Theme.colors.critical
        font.family: Theme.fonts.sans
        font.pixelSize: 13

        Behavior on opacity {
            MotionAnimation {
                duration: Theme.motion.fast
            }
        }
    }

    SequentialAnimation {
        id: shakeAnimation
        NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: -10; duration: 50 }
        NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: 10; duration: 70 }
        NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: -5; duration: 60 }
        NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: 0; duration: 50 }
    }
}
