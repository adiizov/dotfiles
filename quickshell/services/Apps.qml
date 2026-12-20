pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Installed applications: search and launch.
//
// Launches are counted and saved, so the apps you open most rise to the top:
// they fill the list when the search is empty and win ties while typing.
Singleton {
    id: root

    // Apps meant to appear in menus, alphabetically.
    readonly property list<DesktopEntry> all: DesktopEntries.applications.values
        .filter(entry => !entry.noDisplay)
        .sort((a, b) => a.name.localeCompare(b.name))

    // Every app, best match for `query` first, and how many at the top actually match.
    // Nothing is dropped: the launcher keeps non-matches below, dimmed, so the list
    // reshuffles instead of shrinking. An empty query matches everything, most used first.
    function rank(query: string): var {
        const text = query.trim().toLowerCase();
        const scored = all.map(entry => ({
                    entry,
                    score: text === "" ? 1 : matchScore(entry, text)
                }));
        scored.sort((a, b) => {
            const matchFirst = (b.score > 0) - (a.score > 0);
            const better = (b.score + usage(b.entry)) - (a.score + usage(a.entry));
            return matchFirst || better || a.entry.name.localeCompare(b.entry.name);
        });
        return {
            entries: scored.map(result => result.entry),
            matchCount: scored.filter(result => result.score > 0).length
        };
    }

    function launch(entry: DesktopEntry) {
        const counts = state.launches;
        counts[entry.id] = (counts[entry.id] ?? 0) + 1;
        state.launches = counts; // reassign so the change is noticed and saved
        entry.execute();
    }

    // How well an app matches; 0 means not at all. The name counts most,
    // then the start of any word in it, then the description and keywords.
    function matchScore(entry: DesktopEntry, text: string): int {
        const name = entry.name.toLowerCase();
        if (name.startsWith(text))
            return 100;
        if (name.split(/[\s\-_.]+/).some(word => word.startsWith(text)))
            return 80;
        if (name.includes(text))
            return 60;

        // One or two letters turn up inside too many descriptions to mean anything.
        if (text.length < 3)
            return 0;
        const extra = [entry.genericName, entry.comment, ...entry.keywords].join(" ").toLowerCase();
        return extra.includes(text) ? 30 : 0;
    }

    // A small bonus for frequently used apps, capped so it never beats a better match.
    function usage(entry: DesktopEntry): int {
        return Math.min(state.launches[entry.id] ?? 0, 19);
    }

    FileView {
        path: Quickshell.statePath("launcher.json")
        onAdapterUpdated: writeAdapter()
        // A missing file just means nothing has been launched yet.
        printErrors: false

        JsonAdapter {
            id: state
            property var launches: ({}) // desktop entry id → launch count
        }
    }
}
