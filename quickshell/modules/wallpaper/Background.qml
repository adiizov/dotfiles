import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.services

// The desktop wallpaper, under every window. Shows Wallpaper.stillPath and
// crossfades to the next one when it changes.
//
// Videos play one layer below, in mpvpaper. While one starts, this shows its frame;
// once it plays, this fades out to let it through, and it fades back in before
// switching away, so changes between images and videos crossfade too.
Variants {
    model: Quickshell.screens

    PanelWindow {
        id: window

        required property ShellScreen modelData

        screen: modelData
        color: "transparent"

        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.namespace: "quickshell-wallpaper"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        exclusionMode: ExclusionMode.Ignore
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        // Clicks go through to whatever is below.
        mask: Region {}

        // Two images take turns: the new picture loads into the back one and fades
        // in over the front one, then they swap roles.
        property WallpaperImage front: first
        property WallpaperImage back: second

        function show(path: string) {
            if (path === "") {
                if (front.path !== "") {
                    fadeOut.fading = front;
                    fadeOut.restart(); // no wallpaper: fade to the black underneath
                }
                return;
            }
            // A fade to black that is still going would blank the new picture at its end.
            if (fadeOut.running) {
                fadeOut.stop();
                front.opacity = 1;
            }
            // Same for a fade-in: its end clears the back image, where this one loads.
            if (fadeIn.running) {
                fadeIn.stop();
                front.opacity = 1;
            }
            if (path !== front.path)
                back.path = path;
        }

        function bringForward(loaded: WallpaperImage) {
            if (loaded !== back)
                return;
            back = front;
            front = loaded;
            front.z = 1;
            back.z = 0;
            fadeIn.restart();
        }

        Component.onCompleted: show(Wallpaper.stillPath)

        Connections {
            target: Wallpaper

            function onStillPathChanged() {
                window.show(Wallpaper.stillPath);
            }
        }

        Item {
            anchors.fill: parent
            opacity: Wallpaper.videoPlaying ? 0 : 1

            Behavior on opacity {
                MotionAnimation {}
            }

            // Shown when there is no wallpaper, or the file is gone.
            Rectangle {
                anchors.fill: parent
                color: "black"
                visible: !Wallpaper.isVideo
            }

            WallpaperImage {
                id: first
                onReady: window.bringForward(first)
            }

            WallpaperImage {
                id: second
                onReady: window.bringForward(second)
            }
        }

        MotionAnimation {
            id: fadeIn
            target: window.front
            property: "opacity"
            from: 0
            to: 1
            onFinished: window.back.path = ""
        }

        // Fades out the picture that was in front when it started, and clears that one
        // (not whatever is in front by the end).
        MotionAnimation {
            id: fadeOut
            property WallpaperImage fading
            target: fading
            property: "opacity"
            to: 0
            onFinished: fading.path = ""
        }
    }
}
