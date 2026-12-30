import QtQuick
import qs.config
import qs.components

// A month calendar, opened by clicking the clock in the expanded island (or
// `qs ipc call calendar toggle`). Weeks start on Monday; today is filled with the accent.
// Left/Right or the arrows change the month, Home (or the title) goes back to this
// month, Escape closes.
Item {
    id: root

    property bool shown: false

    signal closeRequested

    // The month on show: any date in it.
    property date month: new Date()
    readonly property date today: new Date()

    readonly property int year: month.getFullYear()
    readonly property int monthIndex: month.getMonth()
    // Monday-first offset of the 1st, and how many days the month has.
    readonly property int lead: (new Date(year, monthIndex, 1).getDay() + 6) % 7
    readonly property int days: new Date(year, monthIndex + 1, 0).getDate()
    readonly property int rows: Math.ceil((lead + days) / 7)

    readonly property var monthNames: ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
    readonly property var weekdays: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]

    function shift(months: int) {
        month = new Date(year, monthIndex + months, 1);
    }

    implicitWidth: Theme.calendar.width
    implicitHeight: 2 * Theme.calendar.padding + header.height + 8 + Theme.calendar.cell * 0.7 + rows * Theme.calendar.cell

    opacity: shown ? 1 : 0
    visible: opacity > 0

    Behavior on opacity {
        MotionAnimation {
            duration: Theme.motion.fast
        }
    }

    onShownChanged: {
        if (shown) {
            month = new Date();
            keys.forceActiveFocus();
        }
    }

    Item {
        id: keys
        focus: true
        Keys.onLeftPressed: root.shift(-1)
        Keys.onRightPressed: root.shift(1)
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Home)
                root.month = new Date();
        }
    }

    PanelHeader {
        id: header
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: Theme.calendar.padding
        title: `${root.monthNames[root.monthIndex]} ${root.year}`

        IconButton {
            size: 30
            onClicked: root.shift(-1)

            Text {
                text: "‹"
                color: Theme.colors.text
                font.pixelSize: 22
            }
        }

        IconButton {
            size: 30
            onClicked: root.shift(1)

            Text {
                text: "›"
                color: Theme.colors.text
                font.pixelSize: 22
            }
        }
    }

    // Clicking the title goes back to this month.
    MouseArea {
        anchors.left: header.left
        anchors.verticalCenter: header.verticalCenter
        anchors.leftMargin: 40 // past the back arrow
        width: 200
        height: header.height
        cursorShape: Qt.PointingHandCursor
        onClicked: root.month = new Date()
    }

    Grid {
        id: grid
        anchors.top: header.bottom
        anchors.topMargin: 8
        anchors.horizontalCenter: parent.horizontalCenter
        columns: 7

        Repeater {
            model: root.weekdays

            Text {
                required property string modelData
                required property int index
                width: Theme.calendar.cell
                height: Theme.calendar.cell * 0.7
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: modelData
                color: index >= 5 ? Theme.colors.muted : Theme.colors.subtext
                font.family: Theme.fonts.sans
                font.pixelSize: Theme.fonts.px(11)
            }
        }

        Repeater {
            model: root.rows * 7

            Item {
                required property int index
                readonly property int day: index - root.lead + 1
                readonly property bool inMonth: day >= 1 && day <= root.days
                readonly property bool isToday: inMonth && day === root.today.getDate() && root.monthIndex === root.today.getMonth() && root.year === root.today.getFullYear()

                width: Theme.calendar.cell
                height: Theme.calendar.cell

                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width - 6
                    height: width
                    radius: width / 2
                    visible: parent.isToday
                    color: Theme.colors.accent
                }

                Text {
                    anchors.centerIn: parent
                    visible: parent.inMonth
                    text: parent.day
                    color: parent.isToday ? Theme.colors.accentText : (index % 7 >= 5 ? Theme.colors.subtext : Theme.colors.text)
                    font.family: Theme.fonts.mono
                    font.pixelSize: Theme.fonts.px(13)
                    font.weight: parent.isToday ? Font.Bold : Font.Normal
                }
            }
        }
    }
}
