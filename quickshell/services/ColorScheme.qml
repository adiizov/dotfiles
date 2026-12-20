pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Which colors the shell uses: one of the ready-made themes (config/Palettes.qml),
// or "auto", a palette taken from the current wallpaper by matugen.
// Theme.colors reads from `palette`, so changing it recolors everything.
//
// Hyprland's window borders follow along: the border colors are written to
// ~/.config/hypr/colors.lua (which hyprland.lua loads at startup) and applied live.
Singleton {
    id: root

    // "auto" or a theme name from Palettes.presets. Saved with the wallpaper choice.
    readonly property string mode: Wallpaper.colorMode || Palettes.presets[0].name

    // The last palette made from the wallpaper. Until there is one, auto mode
    // looks like the default theme.
    property var autoPalette: null

    readonly property var palette: {
        if (mode === "auto")
            return autoPalette ?? Palettes.presets[0].colors;
        return (Palettes.find(mode) ?? Palettes.presets[0]).colors;
    }

    function setMode(newMode: string) {
        Wallpaper.colorMode = newMode;
    }

    // Asks matugen for a palette from the wallpaper's picture (a video's frame for videos).
    function updateAutoPalette() {
        if (mode !== "auto" || Wallpaper.stillPath === "")
            return;
        matugen.running = false;
        matugen.command = ["matugen", "image", Wallpaper.stillPath, "--mode", "dark", "--json", "hex", "--dry-run", "--prefer", "saturation"];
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

    onModeChanged: updateAutoPalette()
    Component.onCompleted: updateAutoPalette()

    Connections {
        target: Wallpaper

        function onStillPathChanged() {
            root.updateAutoPalette();
        }
    }

    Process {
        id: matugen

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.autoPalette = root.paletteFromMatugen(JSON.parse(text));
                } catch (error) {
                    // matugen failed or isn't installed: keep the colors we have.
                    console.warn(`ColorScheme: couldn't read matugen's palette (${error})`);
                }
            }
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
}
