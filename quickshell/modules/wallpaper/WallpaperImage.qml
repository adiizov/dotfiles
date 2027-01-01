import QtQuick
import qs.components

// One full-screen wallpaper picture, cropped to fill the screen.
// Says when a newly set picture has loaded, so Background can fade it in.
// Retries while the file is still being written (see FileImage).
FileImage {
    signal ready

    anchors.fill: parent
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
