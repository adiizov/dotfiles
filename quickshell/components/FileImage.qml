import QtQuick
import Quickshell.Io

// An image loaded from a file path, that catches up with a file still being written.
//
// A wallpaper that is being downloaded or copied shows up in the folder before it is
// whole. Qt then either refuses it ("Unsupported image format") or draws the part it
// got, gray below, and a plain Image never looks again, so it stays broken until a
// restart. The folder model doesn't say when a file's contents change either.
//
// So after each load this looks at the file: while it was changed in the last few
// seconds, it checks again shortly and reloads if the size moved. A load that failed
// on a file that isn't changing gets a couple more tries, then is left alone.
Image {
    id: root

    // A file path, or "" for nothing.
    property string path: ""

    // Bumped to make Qt read the file again (see `source`).
    property int attempt: 0
    // Size of the file when it was last loaded, in bytes.
    property real loadedSize: -1
    property int failedTries: 0

    // Each part of the path is escaped, so names with spaces, "#" or Cyrillic load fine.
    // The `?v=` part only makes the URL new, so Qt really reads the file again.
    source: path === "" ? "" : "file://" + path.split("/").map(encodeURIComponent).join("/") + (attempt > 0 ? `?v=${attempt}` : "")

    onPathChanged: {
        recheck.stop();
        attempt = 0;
        failedTries = 0;
        loadedSize = -1;
    }

    onStatusChanged: {
        if (path !== "" && (status === Image.Ready || status === Image.Error)) {
            probe.afterLoad = true;
            probe.run();
        }
    }

    function reload() {
        attempt++;
    }

    Process {
        id: probe

        property bool afterLoad: false

        function run() {
            running = false;
            command = ["stat", "-c", "%s %Y", root.path];
            running = true;
        }

        stdout: StdioCollector {
            onStreamFinished: {
                const [size, modified] = text.trim().split(" ").map(Number);
                if (isNaN(size))
                    return;
                const fresh = Date.now() / 1000 - modified < 10;

                if (probe.afterLoad) {
                    probe.afterLoad = false;
                    root.loadedSize = size;
                    if (fresh || root.status === Image.Error)
                        recheck.restart();
                    return;
                }

                if (size !== root.loadedSize)
                    root.reload(); // it grew since: read it again
                else if (fresh)
                    recheck.restart(); // still being written, maybe
                else if (root.status === Image.Error && root.failedTries++ < 2)
                    root.reload(); // settled but unread: one or two more tries
            }
        }
    }

    Timer {
        id: recheck
        interval: 1500
        onTriggered: probe.run()
    }
}
