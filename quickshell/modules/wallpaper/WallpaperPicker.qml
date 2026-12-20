import QtQuick
import Qt.labs.folderlistmodel
import qs.config
import qs.components
import qs.services

// Wallpaper picker: a grid of everything in ~/Pictures/Wallpapers, images and videos.
// Arrows move, Enter or a click applies (the picker stays open to try others),
// Escape closes. The row on the right picks where the colors come from.
Item {
    id: root

    property bool shown: false

    signal closeRequested

    readonly property int rows: Math.max(1, Math.ceil(files.count / Theme.picker.columns))
    readonly property int visibleRows: Math.min(rows, Theme.picker.maxRows)
    readonly property int cellWidth: Theme.picker.tileWidth + Theme.picker.spacing
    readonly property int cellHeight: Theme.picker.tileHeight + Theme.picker.spacing

    implicitWidth: Theme.picker.width
    implicitHeight: 2 * Theme.picker.padding + Theme.picker.headerHeight + Theme.picker.spacing + visibleRows * cellHeight - Theme.picker.spacing

    opacity: shown ? 1 : 0
    visible: opacity > 0

    Behavior on opacity {
        MotionAnimation {
            duration: Theme.motion.fast
        }
    }

    // Every opening starts on the current wallpaper, with the keyboard in the grid.
    onShownChanged: {
        if (!shown)
            return;
        grid.currentIndex = Math.max(0, files.indexOf(`file://${Wallpaper.path}`));
        grid.positionViewAtIndex(grid.currentIndex, GridView.Contain);
        grid.forceActiveFocus();
    }

    FolderListModel {
        id: files
        folder: `file://${Wallpaper.folder}`
        showDirs: false
        // Both cases: photos often come as .JPG, videos from phones as .MOV.
        nameFilters: [...Wallpaper.imageExtensions, ...Wallpaper.videoExtensions].reduce((filters, ext) => [...filters, `*.${ext}`, `*.${ext.toUpperCase()}`], [])
        sortField: FolderListModel.Name
    }

    Item {
        id: header
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.picker.padding
        height: Theme.picker.headerHeight

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            text: "Wallpapers"
            color: Theme.colors.text
            font.family: Theme.fonts.sans
            font.pixelSize: 16
            font.weight: Font.Medium
        }

        ColorModeRow {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    // The grid's cells include the gap after each tile, so it reaches into the right
    // padding by one gap; the last column's gap falls in the padding.
    GridView {
        id: grid
        anchors.left: parent.left
        anchors.top: header.bottom
        anchors.leftMargin: Theme.picker.padding
        anchors.topMargin: Theme.picker.spacing
        width: Theme.picker.columns * root.cellWidth
        height: root.visibleRows * root.cellHeight
        cellWidth: root.cellWidth
        cellHeight: root.cellHeight
        model: files
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        highlightFollowsCurrentItem: false
        keyNavigationWraps: true

        delegate: Item {
            id: cell

            required property int index
            required property string filePath

            width: root.cellWidth
            height: root.cellHeight

            WallpaperTile {
                // Inset so the scaled-up selection and its ring aren't clipped.
                x: 3
                y: 3
                width: Theme.picker.tileWidth - 6
                height: Theme.picker.tileHeight - 6
                path: cell.filePath
                selected: cell.index === grid.currentIndex && grid.activeFocus
                onClicked: {
                    grid.currentIndex = cell.index;
                    Wallpaper.set(cell.filePath);
                }
            }
        }

        Keys.onEscapePressed: root.closeRequested()
        Keys.onReturnPressed: Wallpaper.set(files.get(currentIndex, "filePath"))
        Keys.onEnterPressed: Wallpaper.set(files.get(currentIndex, "filePath"))
    }

    Text {
        anchors.centerIn: grid
        visible: files.status === FolderListModel.Ready && files.count === 0
        text: "Put images or videos in ~/Pictures/Wallpapers"
        color: Theme.colors.subtext
        font.family: Theme.fonts.sans
        font.pixelSize: 13
    }
}
