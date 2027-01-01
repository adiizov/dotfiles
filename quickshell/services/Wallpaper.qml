pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// The desktop wallpaper: an image or a video from ~/Pictures/Wallpapers.
//
// Images are drawn by Quickshell (modules/wallpaper/Background.qml). Videos are
// played underneath by mpvpaper, a small mpv-based wallpaper player that decodes
// on the graphics card and pauses while windows cover it.
//
// Everything that needs a picture of the wallpaper (the background while a video
// starts, thumbnails, the lock screen, automatic colors) uses `stillPath`: the image
// itself, or for a video one frame taken out of it with ffmpeg and cached.

Singleton {
    id: root

    readonly property string folder: `${Quickshell.env("HOME")}/Pictures/Wallpapers`
    readonly property list<string> imageExtensions: ["jpg", "jpeg", "png", "webp"]
    readonly property list<string> videoExtensions: ["mov", "mp4", "webm", "mkv"]

    // The chosen file, or "" for none (a plain black background). It switches only
    // once the new file is known to exist, never passing through "" on the way:
    // the background would start fading to black for that moment.
    readonly property string path: checkedPath
    readonly property bool isVideo: isVideoFile(path)
    // A picture of the wallpaper: the image itself, or a video's frame once it is ready.
    readonly property string stillPath: isVideo ? (framePaths[path] ?? "") : path
    // True once mpvpaper is showing the current video.
    property bool videoPlaying: false

    // Paths of video frames that exist in the cache, by video path.
    property var framePaths: ({})
    // The saved path, once `test -e` has found it; "" if it is missing.
    property string checkedPath: ""
    property bool mpvpaperInstalled: false

    function set(newPath: string) {
        state.path = newPath;
    }

    function extension(file: string): string {
        return file.slice(file.lastIndexOf(".") + 1).toLowerCase();
    }

    function isVideoFile(file: string): bool {
        return videoExtensions.includes(extension(file));
    }

    // Where a video's frame is cached. The name comes from the video's path, so renaming
    // the video makes a new frame; old ones are small and harmless.
    function framePath(video: string): string {
        const cache = Quickshell.env("XDG_CACHE_HOME") || `${Quickshell.env("HOME")}/.cache`;
        return `${cache}/quickshell/wallpapers/${Qt.md5(video)}.jpg`;
    }

    // Makes sure a video's frame exists, extracting it if needed. One at a time:
    // a large video can take a few seconds, and the rest wait in line.
    function requestFrame(video: string) {
        if (framePaths[video] || frameQueue.includes(video))
            return;
        frameQueue = [...frameQueue, video];
        extractNextFrame();
    }

    property list<string> frameQueue: []

    function extractNextFrame() {
        if (frameExtractor.running || frameQueue.length === 0)
            return;
        const video = frameQueue[0];
        const out = framePath(video);
        frameExtractor.video = video;
        // `test -e` first: a frame from an earlier run is reused without starting ffmpeg.
        frameExtractor.command = ["sh", "-c", 'mkdir -p "$(dirname "$2")" && { test -e "$2" || ffmpeg -y -loglevel error -ss 1 -i "$1" -frames:v 1 -vf scale=1920:-2 "$2"; }', "sh", video, out];
        frameExtractor.running = true;
    }

    // How many times each video's frame has failed. A video that is still being
    // downloaded can't be read yet, so a failed one is tried again a few times,
    // with growing pauses (5 s, 10 s, ...), before giving up.
    property var frameFailures: ({})

    function frameFailed(video: string) {
        const failures = (frameFailures[video] ?? 0) + 1;
        frameFailures = Object.assign({}, frameFailures, { [video]: failures });
        if (failures > 6) {
            console.warn(`Wallpaper: couldn't take a frame out of ${video}`);
            return;
        }
        const timer = frameRetry.createObject(root, { interval: 5000 * failures, video });
        timer.start();
    }

    Component {
        id: frameRetry

        Timer {
            property string video
            onTriggered: {
                root.requestFrame(video);
                destroy();
            }
        }
    }

    // isVideo may not have caught up with path yet inside these handlers, so they
    // ask isVideoFile(path) directly.
    onPathChanged: {
        if (isVideoFile(path))
            requestFrame(path);
        updatePlayer();
    }

    // The saved file may have been deleted or renamed since. The check prints the
    // path it looked at, so a late answer about an older choice is ignored.
    Process {
        id: existenceCheck
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.split("\n");
                if (lines[1] === state.path)
                    root.checkedPath = lines[0] === "ok" ? lines[1] : "";
            }
        }
    }

    function checkExists() {
        if (state.path === "") {
            checkedPath = "";
            return;
        }
        existenceCheck.running = false;
        existenceCheck.command = ["sh", "-c", 'if test -e "$1"; then echo ok; else echo missing; fi; printf %s "$1"', "sh", state.path];
        existenceCheck.running = true;
    }

    Connections {
        target: state
        function onPathChanged() {
            root.checkExists();
        }
    }

    Component.onCompleted: checkExists()

    Process {
        id: frameExtractor

        property string video: ""

        onExited: code => {
            if (code === 0)
                root.framePaths = Object.assign({}, root.framePaths, { [video]: root.framePath(video) });
            root.frameQueue = root.frameQueue.filter(item => item !== video);
            if (code !== 0)
                root.frameFailed(video);
            root.extractNextFrame();
        }
    }

    // Starts, restarts or stops mpvpaper to match the current wallpaper. A running
    // process doesn't pick up a new command, so a new video means stop, then start.
    function updatePlayer() {
        videoPlayer.running = false;
        if (isVideoFile(path) && mpvpaperInstalled)
            playerStart.restart();
    }

    onMpvpaperInstalledChanged: updatePlayer()

    Timer {
        id: playerStart
        interval: 50
        onTriggered: {
            if (!root.isVideoFile(root.path))
                return;
            videoPlayer.command = ["mpvpaper", "-p", "-a", "FULL", "-o", "no-audio loop-file=inf hwdec=auto-safe panscan=1.0", "ALL", root.path];
            videoPlayer.running = true;
        }
    }

    // mpvpaper: silent, looping, hardware-decoded, paused while hidden or under a
    // fullscreen window, on every monitor.
    Process {
        id: videoPlayer
        onRunningChanged: {
            if (running)
                playingDelay.restart();
            else
                root.videoPlaying = false;
        }
    }

    // mpvpaper prints nothing reliable when the first frame is up; this is long enough.
    Timer {
        id: playingDelay
        interval: 700
        onTriggered: root.videoPlaying = videoPlayer.running
    }

    Process {
        command: ["sh", "-c", "command -v mpvpaper"]
        running: true
        onExited: code => root.mpvpaperInstalled = code === 0
    }

    // `qs ipc call wallpaper set /path/to/file` sets a wallpaper from a script;
    // toggle/open/close show the picker in the island (from Settings; no key of its own).
    IpcHandler {
        target: "wallpaper"

        function set(path: string): void {
            root.set(path);
        }
        function toggle(): void {
            Panels.toggle("wallpaper");
        }
        function open(): void {
            Panels.open("wallpaper");
        }
        function close(): void {
            Panels.close();
        }
    }

    FileView {
        path: Quickshell.statePath("wallpaper.json")
        onAdapterUpdated: writeAdapter()
        // A missing file just means nothing has been chosen yet.
        printErrors: false

        JsonAdapter {
            id: state
            property string path: ""
        }
    }
}
