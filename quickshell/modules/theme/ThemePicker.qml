import QtQuick
import qs.config
import qs.components
import qs.services

// Theme panel (Super+T): one grid of every color theme, the styles made from the
// current wallpaper first, then the fixed themes. It scrolls past three rows.
//
// Dark and light each have their own list: the wallpaper styles, then that appearance's
// fixed themes; the switch in the header (or D / L) changes the appearance.
// Arrows move and apply the theme at once, so you see it right away; a click applies,
// Enter or Escape closes.
Item {
    id: root

    property bool shown: false

    signal closeRequested

    // Every choice in grid order: the wallpaper styles, then the fixed themes.
    readonly property var choices: [
        ...Palettes.wallpaperVariants.map(variant => ({ mode: `wallpaper:${variant.id}` })),
        ...Palettes.presetsFor(ColorScheme.appearance).map(preset => ({ mode: preset.name }))
    ]

    readonly property int cellWidth: Theme.themes.cardWidth + Theme.themes.spacing
    readonly property int cellHeight: Theme.themes.cardHeight + Theme.themes.spacing
    readonly property int rows: Math.ceil(choices.length / Theme.themes.columns)
    readonly property real visibleRows: Math.min(rows, Theme.themes.visibleRows)

    function select(index: int) {
        if (index < 0 || index >= choices.length)
            return;
        const choice = choices[index];
        if (ColorScheme.paletteFor(choice.mode) === null)
            return; // a wallpaper style that isn't ready yet
        grid.currentIndex = index;
        reveal(index);
        ColorScheme.setMode(choice.mode);
    }

    // Scrolls just enough to show a card's row in full, keeping the sliver of the next
    // row at the bottom rather than a cut-off row at the top.
    function reveal(index: int) {
        const row = Math.floor(index / Theme.themes.columns);
        const top = row * cellHeight;
        const bottom = top + Theme.themes.cardHeight;
        const fullRows = Math.floor(Theme.themes.visibleRows);
        const maxY = Math.max(0, grid.contentHeight - grid.height);
        if (top < grid.contentY)
            grid.contentY = top;
        else if (bottom > grid.contentY + fullRows * cellHeight)
            grid.contentY = Math.min(maxY, (row - fullRows + 1) * cellHeight);
    }

    implicitWidth: Theme.themes.width
    implicitHeight: 2 * Theme.themes.padding + Theme.themes.headerHeight + Theme.themes.spacing + Math.round(visibleRows * cellHeight) - Theme.themes.spacing

    opacity: shown ? 1 : 0
    visible: opacity > 0

    Behavior on opacity {
        MotionAnimation {
            duration: Theme.motion.fast
        }
    }

    // Every opening starts on the active theme, with the keyboard here.
    onShownChanged: {
        if (!shown)
            return;
        showActive();
        grid.forceActiveFocus();
    }

    function showActive() {
        grid.currentIndex = Math.max(0, choices.findIndex(choice => choice.mode === ColorScheme.mode));
        grid.contentY = 0;
        reveal(grid.currentIndex);
    }

    // Switching appearance swaps the list: land on that appearance's theme.
    Connections {
        target: ColorScheme

        function onAppearanceChanged() {
            if (root.shown)
                root.showActive();
        }
    }

    PanelHeader {
        id: header
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.themes.padding
        title: "Theme"
        note: Wallpaper.stillPath === "" ? "pick a wallpaper for its styles (Super+W)" : ""

        TextButton {
            text: "Dark"
            primary: !ColorScheme.isLight
            onClicked: ColorScheme.setAppearance("dark")
        }

        TextButton {
            text: "Light"
            primary: ColorScheme.isLight
            onClicked: ColorScheme.setAppearance("light")
        }
    }

    // The cells include the gap after each card, so the grid reaches into the right
    // padding by one gap; the last column's gap falls in the padding.
    GridView {
        id: grid
        anchors.left: parent.left
        anchors.top: header.bottom
        anchors.leftMargin: Theme.themes.padding
        anchors.topMargin: Theme.themes.spacing
        width: Theme.themes.columns * root.cellWidth
        height: Math.round(root.visibleRows * root.cellHeight) - Theme.themes.spacing
        cellWidth: root.cellWidth
        cellHeight: root.cellHeight
        model: root.choices
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        highlightFollowsCurrentItem: false

        delegate: ThemeCard {
            required property var modelData
            required property int index

            width: Theme.themes.cardWidth
            height: Theme.themes.cardHeight
            name: ColorScheme.nameFor(modelData.mode).toLowerCase()
            colors: ColorScheme.paletteFor(modelData.mode)
            active: ColorScheme.mode === modelData.mode
            selected: grid.currentIndex === index && grid.activeFocus && !active
            onClicked: root.select(index)
        }

        Keys.onEscapePressed: root.closeRequested()
        Keys.onReturnPressed: root.closeRequested()
        Keys.onEnterPressed: root.closeRequested()
        Keys.onLeftPressed: root.select(currentIndex - 1)
        Keys.onRightPressed: root.select(currentIndex + 1)
        Keys.onUpPressed: root.select(currentIndex - Theme.themes.columns)
        Keys.onDownPressed: root.select(currentIndex + Theme.themes.columns)
        Keys.onTabPressed: root.select(currentIndex + 1)
        Keys.onBacktabPressed: root.select(currentIndex - 1)
        Keys.onPressed: event => {
            event.accepted = event.key === Qt.Key_D || event.key === Qt.Key_L;
            if (event.key === Qt.Key_D)
                ColorScheme.setAppearance("dark");
            else if (event.key === Qt.Key_L)
                ColorScheme.setAppearance("light");
        }
    }
}
