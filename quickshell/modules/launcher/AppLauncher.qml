import QtQuick
import Quickshell
import qs.config
import qs.services
import qs.components
import qs.components.icons

// App launcher: type to search, arrows to move, Enter to open, Escape to close.
//
// While you type the list reflows instead of snapping: apps that stop matching
// drop away and fade out, the remaining ones glide up into their new places,
// and the island shrinks or grows smoothly around them.
// With an empty search, your most used apps come first.
Item {
    id: root

    property bool shown: false
    property int selectedIndex: 0 // position in the ranking, always among the matches

    signal closeRequested

    readonly property var ranking: Apps.rank(query.text)
    readonly property int matchCount: ranking.matchCount

    // Desktop entry id → its row in the ranking, so each row knows where to slide.
    readonly property var positions: {
        const map = {};
        ranking.entries.forEach((entry, index) => map[entry.id] = index);
        return map;
    }

    readonly property int visibleRows: Math.min(matchCount, Theme.launcher.maxRows)

    function launch(entry: DesktopEntry) {
        Apps.launch(entry);
        closeRequested();
    }

    function select(index: int) {
        if (matchCount === 0)
            return;
        selectedIndex = (index + matchCount) % matchCount; // wraps around both ways
        scrollToSelected();
    }

    function launchSelected() {
        if (matchCount > 0)
            launch(ranking.entries[selectedIndex]);
    }

    // Scroll just enough to bring the selected row into view.
    function scrollToSelected() {
        const top = selectedIndex * Theme.launcher.rowHeight;
        const bottom = top + Theme.launcher.rowHeight;
        if (top < list.contentY)
            list.contentY = top;
        else if (bottom > list.contentY + list.height)
            list.contentY = bottom - list.height;
    }

    implicitHeight: 2 * Theme.launcher.padding + searchBar.height + Theme.launcher.spacing + list.height

    opacity: shown ? 1 : 0
    visible: opacity > 0

    Behavior on opacity {
        MotionAnimation {
            duration: Theme.motion.fast
        }
    }

    // Every opening starts fresh, with the cursor in the search field.
    onShownChanged: {
        if (shown) {
            query.text = "";
            query.forceActiveFocus();
        }
    }

    Item {
        id: searchBar
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.launcher.padding
        height: Theme.launcher.searchHeight

        SearchIcon {
            id: searchIcon
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.colors.accent
        }

        TextInput {
            id: query
            anchors.left: searchIcon.right
            anchors.leftMargin: 14
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.colors.text
            selectionColor: Theme.colors.accent
            selectedTextColor: Theme.colors.accentText
            font.family: Theme.fonts.sans
            font.pixelSize: Theme.fonts.px(17)
            clip: true

            onTextChanged: {
                root.selectedIndex = 0;
                list.contentY = 0;
            }

            Keys.onEscapePressed: root.closeRequested()
            Keys.onDownPressed: root.select(root.selectedIndex + 1)
            Keys.onUpPressed: root.select(root.selectedIndex - 1)
            Keys.onTabPressed: root.select(root.selectedIndex + 1)
            Keys.onBacktabPressed: root.select(root.selectedIndex - 1)
            Keys.onReturnPressed: root.launchSelected()
            Keys.onEnterPressed: root.launchSelected()

            Text {
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                visible: query.text === ""
                text: "Search apps"
                color: Theme.colors.subtext
                font: query.font
            }
        }
    }

    // Thin line between the search field and the results.
    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: searchBar.bottom
        anchors.leftMargin: Theme.launcher.padding
        anchors.rightMargin: Theme.launcher.padding
        height: 1
        color: Theme.colors.track
    }

    // Rows are positioned by hand instead of by a ListView, so that when the ranking
    // changes each row glides to its new place rather than the list being rebuilt.
    // A row that stops matching stays where it was, then drops a little and fades out.
    Flickable {
        id: list
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: searchBar.bottom
        anchors.topMargin: Theme.launcher.spacing
        anchors.leftMargin: Theme.launcher.padding
        anchors.rightMargin: Theme.launcher.padding
        height: root.visibleRows * Theme.launcher.rowHeight
        contentHeight: root.matchCount * Theme.launcher.rowHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Repeater {
            model: Apps.all

            AppRow {
                id: row

                required property var modelData

                readonly property int rank: root.positions[modelData.id] ?? 0
                readonly property bool matches: rank < root.matchCount

                // Where the row was last seen while it matched; leaving rows fall from there.
                property real restingY: 0

                width: list.width
                y: matches ? rank * Theme.launcher.rowHeight : restingY + Theme.launcher.rowHeight / 2
                entry: modelData
                selected: matches && rank === root.selectedIndex
                enabled: matches
                opacity: matches ? 1 : 0
                visible: opacity > 0
                onClicked: root.launch(modelData)

                function rememberPlace() {
                    if (matches)
                        restingY = rank * Theme.launcher.rowHeight;
                }

                Component.onCompleted: rememberPlace()
                onRankChanged: rememberPlace()
                onMatchesChanged: rememberPlace()

                Behavior on y {
                    MotionAnimation {}
                }

                Behavior on opacity {
                    MotionAnimation {}
                }
            }
        }
    }
}
