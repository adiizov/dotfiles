pragma Singleton

import QtQuick
import Quickshell

// The color themes on offer (see services/ColorScheme.qml).
//
// `wallpaperVariants` are styles matugen can build from the current wallpaper;
// `presets` are fixed themes, the island's own first, then well-known editor and
// terminal themes, each in its dark flavor. Every preset fills every color role in
// Theme.colors; adding a theme is adding one more entry.
Singleton {
    // id is matugen's scheme type (without the "scheme-" prefix).
    readonly property var wallpaperVariants: [
        { id: "tonal-spot", name: "Auto" },
        { id: "vibrant", name: "Vibrant" },
        { id: "expressive", name: "Expressive" },
        { id: "fidelity", name: "Faithful" },
        { id: "neutral", name: "Muted" }
    ]

    readonly property var presets: [
        {
            name: "Island",
            colors: {
                island: "#040e0e",
                surface: "#0d1c1a",
                surfaceHover: "#15251f",
                border: "#2a4540",
                track: "#1f2829",
                text: "#ece8e1",
                subtext: "#8f9a97",
                muted: "#33403d",
                accent: "#45cfb2",
                accentText: "#06231d",
                critical: "#e5534b"
            }
        },
        {
            name: "Catppuccin",
            colors: {
                island: "#11111b",
                surface: "#1e1e2e",
                surfaceHover: "#313244",
                border: "#45475a",
                track: "#313244",
                text: "#cdd6f4",
                subtext: "#a6adc8",
                muted: "#45475a",
                accent: "#cba6f7",
                accentText: "#11111b",
                critical: "#f38ba8"
            }
        },
        {
            name: "Tokyo Night",
            colors: {
                island: "#16161e",
                surface: "#1a1b26",
                surfaceHover: "#24283b",
                border: "#414868",
                track: "#24283b",
                text: "#c0caf5",
                subtext: "#a9b1d6",
                muted: "#3b4261",
                accent: "#7aa2f7",
                accentText: "#16161e",
                critical: "#f7768e"
            }
        },
        {
            name: "Gruvbox",
            colors: {
                island: "#1d2021",
                surface: "#282828",
                surfaceHover: "#3c3836",
                border: "#504945",
                track: "#3c3836",
                text: "#ebdbb2",
                subtext: "#a89984",
                muted: "#504945",
                accent: "#fabd2f",
                accentText: "#1d2021",
                critical: "#fb4934"
            }
        },
        {
            name: "Nord",
            colors: {
                island: "#242933",
                surface: "#2e3440",
                surfaceHover: "#3b4252",
                border: "#4c566a",
                track: "#3b4252",
                text: "#eceff4",
                subtext: "#aeb7c6",
                muted: "#434c5e",
                accent: "#88c0d0",
                accentText: "#242933",
                critical: "#bf616a"
            }
        },
        {
            name: "Rosé Pine",
            colors: {
                island: "#191724",
                surface: "#1f1d2e",
                surfaceHover: "#26233a",
                border: "#403d52",
                track: "#26233a",
                text: "#e0def4",
                subtext: "#908caa",
                muted: "#403d52",
                accent: "#ebbcba",
                accentText: "#191724",
                critical: "#eb6f92"
            }
        },
        {
            name: "Dracula",
            colors: {
                island: "#191a21",
                surface: "#282a36",
                surfaceHover: "#343746",
                border: "#44475a",
                track: "#343746",
                text: "#f8f8f2",
                subtext: "#b6b9cf",
                muted: "#44475a",
                accent: "#bd93f9",
                accentText: "#191a21",
                critical: "#ff5555"
            }
        },
        {
            name: "Everforest",
            colors: {
                island: "#232a2e",
                surface: "#2d353b",
                surfaceHover: "#343f44",
                border: "#475258",
                track: "#3d484d",
                text: "#d3c6aa",
                subtext: "#9da9a0",
                muted: "#475258",
                accent: "#a7c080",
                accentText: "#232a2e",
                critical: "#e67e80"
            }
        },
        {
            name: "Kanagawa",
            colors: {
                island: "#16161d",
                surface: "#1f1f28",
                surfaceHover: "#2a2a37",
                border: "#363646",
                track: "#2a2a37",
                text: "#dcd7ba",
                subtext: "#a6a69c",
                muted: "#54546d",
                accent: "#7e9cd8",
                accentText: "#16161d",
                critical: "#e46876"
            }
        }
    ]

    // Light themes, for the light appearance. The island stays dark meanwhile: it uses
    // the dark preset each one names in `dark`.
    readonly property var lightPresets: [
        {
            name: "Catppuccin Latte",
            dark: "Catppuccin",
            colors: {
                island: "#eff1f5",
                surface: "#e6e9ef",
                surfaceHover: "#dce0e8",
                border: "#bcc0cc",
                track: "#ccd0da",
                text: "#4c4f69",
                subtext: "#6c6f85",
                muted: "#9ca0b0",
                accent: "#8839ef",
                accentText: "#eff1f5",
                critical: "#d20f39"
            }
        },
        {
            name: "Rosé Pine Dawn",
            dark: "Rosé Pine",
            colors: {
                island: "#faf4ed",
                surface: "#f2e9e1",
                surfaceHover: "#dfdad9",
                border: "#cecacd",
                track: "#dfdad9",
                text: "#575279",
                subtext: "#797593",
                muted: "#9893a5",
                accent: "#286983",
                accentText: "#faf4ed",
                critical: "#b4637a"
            }
        },
        {
            name: "Gruvbox Light",
            dark: "Gruvbox",
            colors: {
                island: "#fbf1c7",
                surface: "#f2e5bc",
                surfaceHover: "#ebdbb2",
                border: "#bdae93",
                track: "#d5c4a1",
                text: "#3c3836",
                subtext: "#7c6f64",
                muted: "#a89984",
                accent: "#b57614",
                accentText: "#282828",
                critical: "#9d0006"
            }
        },
        {
            name: "Tokyo Night Day",
            dark: "Tokyo Night",
            colors: {
                island: "#e1e2e7",
                surface: "#d0d5e3",
                surfaceHover: "#c4c8da",
                border: "#a8aecb",
                track: "#c4c8da",
                text: "#3760bf",
                subtext: "#6172b0",
                muted: "#848cb5",
                accent: "#2e7de9",
                accentText: "#ffffff",
                critical: "#f52a65"
            }
        },
        {
            name: "Everforest Light",
            dark: "Everforest",
            colors: {
                island: "#fdf6e3",
                surface: "#f4f0d9",
                surfaceHover: "#e6e2cc",
                border: "#bdc3af",
                track: "#e0dcc7",
                text: "#5c6a72",
                subtext: "#829181",
                muted: "#a6b0a0",
                accent: "#8da101",
                accentText: "#2d353b",
                critical: "#f85552"
            }
        }
    ]

    // The fixed themes offered in an appearance ("dark" or "light").
    function presetsFor(appearance: string): var {
        return appearance === "light" ? lightPresets : presets;
    }

    function find(name: string): var {
        return presets.find(preset => preset.name === name) ?? lightPresets.find(preset => preset.name === name) ?? null;
    }
}
