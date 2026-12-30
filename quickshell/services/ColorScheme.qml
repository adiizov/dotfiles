pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Which colors the shell uses. The appearance is "dark" or "light", and each appearance
// has its own theme (its mode), remembered apart. A mode is either
//   - "wallpaper:<variant>": a palette made from the current wallpaper by matugen, in one
//     of several styles (Palettes.wallpaperVariants; "Auto" is the first), or
//   - the name of a ready-made theme (Palettes.presetsFor(appearance)).
//
// There are two palettes:
//   - `palette`, what the island draws with (Theme.colors). Always dark, like the
//     iPhone's island: in light it is the dark side of the light theme.
//   - `appPalette`, what the apps get: Hyprland borders, Ghostty, GTK. Light in light.
//
// The wallpaper palettes are made for every variant, dark and light, whenever the
// wallpaper changes, so the theme panel can show what each would look like.
//
// Hyprland's window borders follow along: the border colors are written to
// ~/.config/hypr/colors.lua (which hyprland.lua loads at startup) and applied live.
Singleton {
    id: root

    readonly property string appearance: state.appearance === "light" ? "light" : "dark"
    readonly property bool isLight: appearance === "light"

    // The theme of the current appearance. The dark one falls back to the old single
    // `mode` saved before there were two appearances.
    readonly property string darkMode: state.darkMode || state.mode || Palettes.presets[0].name
    readonly property string lightMode: state.lightMode || "wallpaper:tonal-spot"
    readonly property string mode: isLight ? lightMode : darkMode

    // Wallpaper variant id → its palette, for the current wallpaper, dark and light. Old
    // palettes stay until new ones arrive, so changing wallpaper never flashes the defaults.
    property var wallpaperPalettes: ({})
    property var lightWallpaperPalettes: ({})

    // What apps get: the current appearance's theme. In light, a wallpaper style that
    // isn't ready yet falls back to the first light theme, never to dark colors.
    readonly property var appPalette: appPaletteIn(appearance)

    // The app palette each appearance would give right now (GTK4 gets both, so its apps
    // can follow a switch without a restart).
    function appPaletteIn(someAppearance: string): var {
        const someMode = someAppearance === "light" ? lightMode : darkMode;
        return paletteIn(someMode, someAppearance) ?? Palettes.presetsFor(someAppearance)[0].colors;
    }

    // What the island draws with: always dark. In light that is the same wallpaper style
    // made dark, or the dark theme a light preset names.
    readonly property var palette: {
        if (!isLight)
            return appPalette;
        if (mode.startsWith("wallpaper:"))
            return wallpaperPalettes[mode.slice("wallpaper:".length)] ?? Palettes.presets[0].colors;
        return Palettes.find(Palettes.find(mode)?.dark ?? "")?.colors ?? Palettes.presets[0].colors;
    }

    // What to call a mode in the panels: the theme's name, "Auto · wallpaper" for the
    // default style made from the wallpaper, or "<style> · wallpaper" for the others.
    function nameFor(someMode: string): string {
        if (someMode.startsWith("wallpaper:")) {
            const id = someMode.slice("wallpaper:".length);
            const variant = Palettes.wallpaperVariants.find(variant => variant.id === id);
            return `${variant?.name ?? id} · wallpaper`;
        }
        return someMode;
    }

    readonly property string modeName: nameFor(mode)

    // Whether a mode is one of the current appearance's themes: a known wallpaper style or
    // one of its presets.
    function offers(someMode: string): bool {
        if (someMode.startsWith("wallpaper:")) {
            const id = someMode.slice("wallpaper:".length);
            return Palettes.wallpaperVariants.some(variant => variant.id === id);
        }
        return Palettes.presetsFor(appearance).some(preset => preset.name === someMode);
    }

    // Sets the theme of the current appearance. A theme from the other appearance's list,
    // or one that doesn't exist, is refused, so the saved state never mixes them.
    function setMode(newMode: string) {
        if (!offers(newMode)) {
            console.warn(`ColorScheme: "${newMode}" isn't a ${appearance} theme`);
            return;
        }
        if (isLight)
            state.lightMode = newMode;
        else
            state.darkMode = newMode;
    }

    function setAppearance(value: string) {
        if (value === "dark" || value === "light")
            state.appearance = value;
    }

    function toggleAppearance() {
        setAppearance(isLight ? "dark" : "light");
    }

    // The colors a mode would give apps in the current appearance right now, or null if
    // they aren't known yet (no wallpaper, or matugen hasn't answered).
    function paletteFor(someMode: string): var {
        return paletteIn(someMode, appearance);
    }

    function paletteIn(someMode: string, someAppearance: string): var {
        if (someMode.startsWith("wallpaper:")) {
            const id = someMode.slice("wallpaper:".length);
            return (someAppearance === "light" ? lightWallpaperPalettes : wallpaperPalettes)[id] ?? null;
        }
        return Palettes.presetsFor(someAppearance).find(preset => preset.name === someMode)?.colors ?? null;
    }

    // Asks matugen for every variant's palette, dark and light, one at a time.
    function updateWallpaperPalettes() {
        if (Wallpaper.stillPath === "")
            return;
        const ids = Palettes.wallpaperVariants.map(variant => variant.id);
        pendingJobs = [...ids.map(id => ({ variant: id, scheme: "dark" })), ...ids.map(id => ({ variant: id, scheme: "light" }))];
        matugen.running = false;
        runNextJob();
    }

    // { variant, scheme } pairs still to ask matugen for.
    property var pendingJobs: []

    function runNextJob() {
        if (matugen.running || pendingJobs.length === 0)
            return;
        matugen.variant = pendingJobs[0].variant;
        matugen.scheme = pendingJobs[0].scheme;
        matugen.source = Wallpaper.stillPath;
        matugen.command = ["matugen", "image", matugen.source, "--mode", matugen.scheme, "--type", `scheme-${matugen.variant}`, "--json", "hex", "--dry-run", "--prefer", "saturation"];
        matugen.running = true;
    }

    // Material You roles from matugen, mapped onto the shell's color roles. In light the
    // lowest container is the brightest, so `island` is still the base background.
    function paletteFromMatugen(json: var, scheme: string): var {
        const role = name => json.colors[name][scheme].color;
        return {
            island: role("surface_container_lowest"),
            surface: role("surface_container"),
            surfaceHover: role("surface_container_high"),
            border: role("outline_variant"),
            track: role("surface_container_highest"),
            text: role("on_surface"),
            subtext: role("on_surface_variant"),
            muted: role("outline_variant"),
            accent: role("primary"),
            accentText: role("on_primary"),
            critical: role("error")
        };
    }

    Component.onCompleted: updateWallpaperPalettes()

    Connections {
        target: Wallpaper

        function onStillPathChanged() {
            root.updateWallpaperPalettes();
        }
    }

    Process {
        id: matugen

        property string variant: ""
        property string scheme: "dark"
        property string source: ""

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const made = { [matugen.variant]: root.paletteFromMatugen(JSON.parse(text), matugen.scheme) };
                    if (matugen.scheme === "light")
                        root.lightWallpaperPalettes = Object.assign({}, root.lightWallpaperPalettes, made);
                    else
                        root.wallpaperPalettes = Object.assign({}, root.wallpaperPalettes, made);
                } catch (error) {
                    // matugen failed or isn't installed: keep the colors we have.
                    console.warn(`ColorScheme: couldn't read matugen's ${matugen.variant} ${matugen.scheme} palette (${error})`);
                }
            }
        }

        onExited: {
            root.pendingJobs = root.pendingJobs.filter(job => job.variant !== variant || job.scheme !== scheme);
            root.runNextJob();
        }
    }

    // `qs ipc call theme set <mode>` picks the current appearance's theme from a script;
    // `qs ipc call theme appearance dark|light|toggle` switches the appearance;
    // toggle/open/close show the theme panel in the island (from Settings; no key of its own).
    IpcHandler {
        target: "theme"

        function set(newMode: string): void {
            root.setMode(newMode);
        }
        function appearance(value: string): void {
            if (value === "toggle")
                root.toggleAppearance();
            else
                root.setAppearance(value);
        }
        function toggle(): void {
            Panels.toggle("theme");
        }
        function open(): void {
            Panels.open("theme");
        }
        function close(): void {
            Panels.close();
        }
    }

    FileView {
        path: Quickshell.statePath("theme.json")
        onAdapterUpdated: writeAdapter()
        // A missing file just means the default theme.
        printErrors: false

        JsonAdapter {
            id: state
            property string appearance: ""
            property string darkMode: ""
            property string lightMode: ""
            // Saved before there were two appearances: read as the dark theme.
            property string mode: ""
        }
    }

    // --- Hyprland window borders -------------------------------------------------

    // A Hyprland color: "rgba(rrggbbaa)".
    function hyprColor(color: color, alpha: real): string {
        const hex = value => Math.round(value * 255).toString(16).padStart(2, "0");
        return `rgba(${hex(color.r)}${hex(color.g)}${hex(color.b)}${hex(alpha)})`;
    }

    // The `col` table of Hyprland's general settings, as Lua.
    readonly property string borderColors: {
        const accent = Qt.color(appPalette.accent);
        const active = `{ colors = { "${hyprColor(accent, 0.93)}", "${hyprColor(accent, 0.45)}" }, angle = 45 }`;
        const inactive = `"${hyprColor(Qt.color(appPalette.border), 0.67)}"`;
        return `{ active_border = ${active}, inactive_border = ${inactive} }`;
    }

    onBorderColorsChanged: applyBorders()

    function applyBorders() {
        // Only inside Hyprland: the login screen (greeter.qml) loads this too, under cage.
        if (!Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE"))
            return;
        bordersFile.setText(`-- Written by Quickshell (services/ColorScheme.qml) when the color theme changes.\nreturn ${borderColors}\n`);
        Quickshell.execDetached(["hyprctl", "eval", `hl.config({ general = { col = ${borderColors} } })`]);
    }

    FileView {
        id: bordersFile
        path: `${Quickshell.env("HOME")}/.config/hypr/colors.lua`
        printErrors: false
        // Written once at startup too, so the file exists and matches the saved theme.
        onLoaded: root.applyBorders()
        onLoadFailed: root.applyBorders()
    }

    // --- Ghostty terminal colors -------------------------------------------------

    // The palette has no ANSI colors, so they are made here: the usual hues, each tinted
    // a little toward the accent so they sit in the theme. Soft and light on a dark
    // background; deeper on a light one, so they still read. Red comes from the theme's
    // own critical color.
    function ansiColor(hue: real, lightness: real): string {
        const base = Qt.hsla(hue / 360, 0.72, lightness, 1);
        const accent = Qt.color(appPalette.accent);
        return Qt.tint(base, Qt.rgba(accent.r, accent.g, accent.b, 0.12)).toString();
    }

    readonly property string terminalColors: {
        const p = appPalette;
        const island = Qt.color(p.island);
        const critical = Qt.color(p.critical);
        const tinted = (color, over, amount) => Qt.tint(Qt.color(color), Qt.rgba(over.r, over.g, over.b, amount)).toString();
        // Lightness of the normal and bright hues: green, yellow, blue, magenta, cyan.
        const hues = [125, 42, 215, 300, 178];
        const normal = isLight ? [0.42, 0.42, 0.42, 0.42, 0.42] : [0.66, 0.68, 0.70, 0.72, 0.64];
        const bright = isLight ? [0.34, 0.34, 0.34, 0.34, 0.34] : [0.76, 0.78, 0.80, 0.82, 0.74];
        const colors = isLight ? [
            p.subtext,                               // 0 black
            p.critical,                              // 1 red
            ...hues.map((hue, i) => ansiColor(hue, normal[i])),
            p.border,                                // 7 white
            tinted(p.subtext, island, 0.30),         // 8 bright black: comments, autosuggestions
            Qt.darker(critical, 1.15).toString(),    // 9 bright red
            ...hues.map((hue, i) => ansiColor(hue, bright[i])),
            p.muted                                  // 15 bright white
        ] : [
            p.surfaceHover,                          // 0 black
            Qt.darker(critical, 1.12).toString(),    // 1 red
            ...hues.map((hue, i) => ansiColor(hue, normal[i])),
            p.subtext,                               // 7 white
            tinted(p.subtext, island, 0.45),         // 8 bright black: comments, autosuggestions
            p.critical,                              // 9 bright red
            ...hues.map((hue, i) => ansiColor(hue, bright[i])),
            p.text                                   // 15 bright white
        ];
        return [
            `background = ${p.island}`,
            `foreground = ${p.text}`,
            `cursor-color = ${p.accent}`,
            `cursor-text = ${p.accentText}`,
            `selection-background = ${p.accent}`,
            `selection-foreground = ${p.accentText}`,
            ...colors.map((color, index) => `palette = ${index}=${color}`)
        ].join("\n");
    }

    onTerminalColorsChanged: applyTerminalColors()

    function applyTerminalColors() {
        if (!Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE"))
            return;
        terminalColorsFile.setText(`# Written by Quickshell (services/ColorScheme.qml) when the color theme changes.\n${terminalColors}\n`);
        // SIGUSR2 makes every open Ghostty reload its config.
        Quickshell.execDetached(["pkill", "-USR2", "-x", "ghostty"]);
    }

    FileView {
        id: terminalColorsFile
        path: `${Quickshell.env("HOME")}/.config/ghostty/colors.ghostty`
        printErrors: false
        // Written before the reload signal goes out.
        blockWrites: true
        onLoaded: root.applyTerminalColors()
        onLoadFailed: root.applyTerminalColors()
    }

    // --- GTK apps ----------------------------------------------------------------

    // adw-gtk3 (GTK3) and libadwaita (GTK4) read these named colors, so apps like Files
    // take the theme; gsettings tells them dark or light.
    function gtkColors(p: var): string {
        const colors = [
            ["accent_color", p.accent],
            ["accent_bg_color", p.accent],
            ["accent_fg_color", p.accentText],
            ["window_bg_color", p.surface],
            ["window_fg_color", p.text],
            ["view_bg_color", p.island],
            ["view_fg_color", p.text],
            ["headerbar_bg_color", p.surface],
            ["headerbar_fg_color", p.text],
            ["sidebar_bg_color", p.island],
            ["sidebar_fg_color", p.text],
            ["card_bg_color", p.surfaceHover],
            ["card_fg_color", p.text],
            ["popover_bg_color", p.surface],
            ["popover_fg_color", p.text],
            ["dialog_bg_color", p.surface],
            ["dialog_fg_color", p.text],
            ["destructive_color", p.critical],
            ["destructive_bg_color", p.critical],
            ["borders", p.border]
        ];
        return colors.map(([name, value]) => `@define-color ${name} ${value};`).join("\n");
    }

    readonly property string gtkHeader: "/* Written by Quickshell (services/ColorScheme.qml) when the color theme changes. */"

    // GTK3 reads ~/.config/gtk-3.0/gtk.css once, at start, so colors there would stick
    // until a restart. Instead they go into a theme of our own on top of adw-gtk3; GTK
    // re-reads a theme when its name changes, so there are two (A and B), and each change
    // is written to the one not in use and then switched to.
    readonly property string gtk3Css: {
        const base = isLight ? "adw-gtk3" : "adw-gtk3-dark";
        return `${gtkHeader}\n@import url("file:///usr/share/themes/${base}/gtk-3.0/gtk.css");\n${gtkColors(appPalette)}\n`;
    }

    // libadwaita follows a dark/light switch live but reads gtk.css once, so it gets both
    // appearances, each under its own media query.
    readonly property string gtk4Css: [
        gtkHeader,
        `@media (prefers-color-scheme: light) {\n${gtkColors(appPaletteIn("light"))}\n}`,
        `@media (prefers-color-scheme: dark) {\n${gtkColors(appPaletteIn("dark"))}\n}`,
        ""
    ].join("\n")

    // The Island theme GTK is on now; read from gsettings at start, so the first change
    // after a restart still goes to the other one.
    property string gtkTheme: ""
    property bool gtkReady: false

    // One switch changes several colors at once; apply them together, so the theme flips
    // once per change and not back again.
    onGtk3CssChanged: gtkTimer.restart()
    onGtk4CssChanged: gtkTimer.restart()

    Timer {
        id: gtkTimer
        interval: 50
        onTriggered: root.applyGtk()
    }

    function applyGtk() {
        // Only inside Hyprland: the login screen (greeter.qml) loads this too, under cage.
        if (!Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE") || !gtkReady)
            return;
        gtkTheme = gtkTheme === "Island-A" ? "Island-B" : "Island-A";
        const themeFile = gtkTheme === "Island-A" ? gtkThemeA : gtkThemeB;
        themeFile.setText(gtk3Css);
        gtk4File.setText(gtk4Css);
        // No colors here, or GTK3 apps would keep their start-up ones.
        gtk3User.setText(`${gtkHeader}\n/* Colors come from the Island-A / Island-B themes. */\n`);
        const set = (key, value) => `gsettings set org.gnome.desktop.interface ${key} ${value}`;
        Quickshell.execDetached(["sh", "-c", [set("color-scheme", isLight ? "prefer-light" : "prefer-dark"), set("gtk-theme", gtkTheme)].join(" && ")]);
    }

    readonly property string themesDir: `${Quickshell.env("HOME")}/.local/share/themes`

    Process {
        running: true
        command: ["sh", "-c", `mkdir -p "${root.themesDir}/Island-A/gtk-3.0" "${root.themesDir}/Island-B/gtk-3.0" && gsettings get org.gnome.desktop.interface gtk-theme`]
        stdout: StdioCollector {
            onStreamFinished: {
                root.gtkTheme = text.trim().replace(/'/g, "");
                root.gtkReady = true;
                root.applyGtk();
            }
        }
    }

    FileView {
        id: gtkThemeA
        path: `${root.themesDir}/Island-A/gtk-3.0/gtk.css`
        printErrors: false
        blockWrites: true
        atomicWrites: true
    }

    FileView {
        id: gtkThemeB
        path: `${root.themesDir}/Island-B/gtk-3.0/gtk.css`
        printErrors: false
        blockWrites: true
        atomicWrites: true
    }

    FileView {
        id: gtk3User
        path: `${Quickshell.env("HOME")}/.config/gtk-3.0/gtk.css`
        printErrors: false
        blockWrites: true
    }

    FileView {
        id: gtk4File
        path: `${Quickshell.env("HOME")}/.config/gtk-4.0/gtk.css`
        printErrors: false
        blockWrites: true
    }
}
