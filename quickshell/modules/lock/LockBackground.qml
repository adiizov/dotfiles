import QtQuick
import QtQuick.Effects
import qs.config
import qs.services

// What the lock screen and the curtain show behind everything: the wallpaper,
// heavily blurred and darkened so the clock and password field read clearly
// (a video's frame for video wallpapers), with the accent glow on top.
// Without a wallpaper, the theme's plain background.
Rectangle {
    color: Theme.colors.island

    Image {
        id: picture
        anchors.fill: parent
        visible: false // drawn through the blur below
        source: Wallpaper.stillPath === "" ? "" : "file://" + Wallpaper.stillPath.split("/").map(encodeURIComponent).join("/")
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        // Blurred anyway, so a half-size decode is plenty and quicker.
        sourceSize.width: width / 2
        sourceSize.height: height / 2
    }

    MultiEffect {
        anchors.fill: parent
        source: picture
        visible: picture.status === Image.Ready
        blurEnabled: true
        blur: 1.0
        blurMax: 64
        autoPaddingEnabled: false
    }

    // Darkens the picture toward the theme's background color.
    Rectangle {
        anchors.fill: parent
        color: Theme.colors.island
        opacity: picture.status === Image.Ready ? 0.55 : 1
    }

    ScreenGlow {
        anchors.fill: parent
    }
}
