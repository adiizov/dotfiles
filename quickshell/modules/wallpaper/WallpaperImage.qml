import QtQuick

// One full-screen wallpaper picture, cropped to fill the screen.
// Says when a newly set picture has loaded, so Background can fade it in.
Image {
    // A file path, or "" for nothing.
    property string path: ""

    signal ready

    anchors.fill: parent
    // Each part of the path is escaped, so names with spaces, "#" or Cyrillic load fine.
    source: path === "" ? "" : "file://" + path.split("/").map(encodeURIComponent).join("/")
    fillMode: Image.PreserveAspectCrop
    asynchronous: true
    cache: false
    opacity: 0
    sourceSize.width: width
    sourceSize.height: height

    onStatusChanged: {
        if (status === Image.Ready)
            ready();
    }
}
