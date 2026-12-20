pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Which colors the shell uses. The mode is either
//   - "wallpaper:<variant>": a palette made from the current wallpaper by matugen, in one
//     of several styles (Palettes.wallpaperVariants; "Auto" is the first), or
//   - the name of a ready-made theme (Palettes.presets).
// Theme.colors reads from `palette`, so changing it recolors everything.
//
// The wallpaper palettes are made for every variant whenever the wallpaper changes, so the
// theme panel can show what each would look like. The choice is saved on its own, apart
// from the wallpaper.
//
// Hyprland's window borders follow along: the border colors are written to
// ~/.config/hypr/colors.lua (which hyprland.lua loads at startup) and applied live.
Singleton {
    id: root

    readonly property string mode: state.mode || Palettes.presets[0].name

    // Wallpaper variant id → its palette, for the current wallpaper. Old palettes stay
    // until new ones arrive, so changing wallpaper never flashes the default colors.
    property var wallpaperPalettes: ({})

    readonly property var palette: paletteFor(mode) ?? Palettes.presets[0].colors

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

    function setMode(newMode: string) {
        state.mode = newMode;
    }

    // The colors a mode would give right now, or null if they aren't known yet
    // (no wallpaper, or matugen hasn't answered).
    function paletteFor(someMode: string): var {
        if (someMode.startsWith("wallpaper:"))
            return wallpaperPalettes[someMode.slice("wallpaper:".length)] ?? null;
        return Palettes.find(someMode)?.colors ?? null;
    }

    // Asks matugen for every variant's palette, one at a time.
    function updateWallpaperPalettes() {
        if (Wallpaper.stillPath === "")
            return;
        pendingVariants = Palettes.wallpaperVariants.map(variant => variant.id);
        matugen.running = false;
        runNextVariant();
    }

    property list<string> pendingVariants: []

    function runNextVariant() {
        if (matugen.running || pendingVariants.length === 0)
            return;
        matugen.variant = pendingVariants[0];
        matugen.source = Wallpaper.stillPath;
        matugen.command = ["matugen", "image", matugen.source, "--mode", "dark", "--type", `scheme-${matugen.variant}`, "--json", "hex", "--dry-run", "--prefer", "saturation"];
        matugen.running = true;
    }

    // Material You roles from matugen, mapped onto the shell's color roles.
    function paletteFromMatugen(json: var): var {
        const role = name => json.colors[name].dark.color;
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
        property string source: ""

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.wallpaperPalettes = Object.assign({}, root.wallpaperPalettes, {
                        [matugen.variant]: root.paletteFromMatugen(JSON.parse(text))
                    });
                } catch (error) {
                    // matugen failed or isn't installed: keep the colors we have.
                    console.warn(`ColorScheme: couldn't read matugen's ${matugen.variant} palette (${error})`);
                }
            }
        }

        onExited: {
            root.pendingVariants = root.pendingVariants.filter(id => id !== variant);
            root.runNextVariant();
        }
    }

    // `qs ipc call theme set <mode>` picks the colors from a script;
    // toggle/open/close show the theme panel in the island (Super+T).
    IpcHandler {
        target: "theme"

        function set(newMode: string): void {
            root.setMode(newMode);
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
        const accent = Qt.color(palette.accent);
        const active = `{ colors = { "${hyprColor(accent, 0.93)}", "${hyprColor(accent, 0.45)}" }, angle = 45 }`;
        const inactive = `"${hyprColor(Qt.color(palette.border), 0.67)}"`;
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

    // The palette has no ANSI colors, so they are made here: the usual hues, soft enough
    // for a dark background, each tinted a little toward the accent so they sit in the
    // theme. Red comes from the theme's own critical color.
    function ansiColor(hue: real, lightness: real): string {
        const base = Qt.hsla(hue / 360, 0.72, lightness, 1);
        const accent = Qt.color(palette.accent);
        return Qt.tint(base, Qt.rgba(accent.r, accent.g, accent.b, 0.12)).toString();
    }

    readonly property string terminalColors: {
        const island = Qt.color(palette.island);
        const critical = Qt.color(palette.critical);
        const tinted = (color, over, amount) => Qt.tint(Qt.color(color), Qt.rgba(over.r, over.g, over.b, amount)).toString();
        const colors = [
            palette.surfaceHover,                    // 0 black
            Qt.darker(critical, 1.12).toString(),    // 1 red
            ansiColor(125, 0.66),                    // 2 green
            ansiColor(42, 0.68),                     // 3 yellow
            ansiColor(215, 0.70),                    // 4 blue
            ansiColor(300, 0.72),                    // 5 magenta
            ansiColor(178, 0.64),                    // 6 cyan
            palette.subtext,                         // 7 white
            tinted(palette.subtext, island, 0.45),   // 8 bright black: comments, autosuggestions
            palette.critical,                        // 9 bright red
            ansiColor(125, 0.76),                    // 10 bright green
            ansiColor(42, 0.78),                     // 11 bright yellow
            ansiColor(215, 0.80),                    // 12 bright blue
            ansiColor(300, 0.82),                    // 13 bright magenta
            ansiColor(178, 0.74),                    // 14 bright cyan
            palette.text                             // 15 bright white
        ];
        return [
            `background = ${palette.island}`,
            `foreground = ${palette.text}`,
            `cursor-color = ${palette.accent}`,
            `cursor-text = ${palette.accentText}`,
            `selection-background = ${palette.accent}`,
            `selection-foreground = ${palette.accentText}`,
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
}
