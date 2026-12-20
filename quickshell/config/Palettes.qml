pragma Singleton

import QtQuick
import Quickshell

// The ready-made color themes. Each one fills every color role in Theme.colors.
// The first is the default. Adding a theme is adding one more entry here.
Singleton {
    readonly property var presets: [
        {
            name: "Teal",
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
            name: "Rose",
            colors: {
                island: "#110709",
                surface: "#1f1114",
                surfaceHover: "#2a171b",
                border: "#4d2d34",
                track: "#2c2023",
                text: "#f2e6e8",
                subtext: "#a3908f",
                muted: "#45353a",
                accent: "#f07a93",
                accentText: "#2e0a12",
                critical: "#e5534b"
            }
        },
        {
            name: "Amber",
            colors: {
                island: "#100b04",
                surface: "#1e170c",
                surfaceHover: "#291f11",
                border: "#4c3c22",
                track: "#2b241a",
                text: "#f1e9dc",
                subtext: "#a39883",
                muted: "#463c2c",
                accent: "#f0b54a",
                accentText: "#2d1d02",
                critical: "#e5534b"
            }
        },
        {
            name: "Violet",
            colors: {
                island: "#0b0812",
                surface: "#171222",
                surfaceHover: "#20192f",
                border: "#3c3155",
                track: "#24202e",
                text: "#ebe7f3",
                subtext: "#9790a5",
                muted: "#3a3448",
                accent: "#a98bf5",
                accentText: "#1a0d3a",
                critical: "#e5534b"
            }
        },
        {
            name: "Ocean",
            colors: {
                island: "#050b13",
                surface: "#0d1724",
                surfaceHover: "#132032",
                border: "#28405c",
                track: "#1c2531",
                text: "#e6edf3",
                subtext: "#8b98a8",
                muted: "#313e4d",
                accent: "#5aa9f0",
                accentText: "#03203b",
                critical: "#e5534b"
            }
        },
        {
            name: "Graphite",
            colors: {
                island: "#0a0a0a",
                surface: "#171717",
                surfaceHover: "#212121",
                border: "#3a3a3a",
                track: "#262626",
                text: "#ededed",
                subtext: "#9a9a9a",
                muted: "#3d3d3d",
                accent: "#d9d9d9",
                accentText: "#141414",
                critical: "#e5534b"
            }
        }
    ]

    function find(name: string): var {
        return presets.find(preset => preset.name === name) ?? null;
    }
}
