# Light and dark appearance, applied everywhere

## Intent

One switch for dark or light, and the chosen theme's colors carried into every app,
not just the island and the terminal. Today Files (Nemo) opens white because the GTK
theme the system asks for (`adw-gtk3-dark`) isn't installed, and GTK apps don't take the
shell's colors at all. The goal is a desktop that looks like one thing: open any app and
it is in the island's colors and the chosen mode.

## Goals

- A dark/light switch: a tile in the control center and a switch in the theme panel
  (Super+T); `qs ipc call theme appearance dark|light|toggle` for scripts.
- In light mode: app windows (GTK), the terminal and window borders go light.
- GTK apps (GTK3 like Nemo, GTK4/libadwaita) take the theme's colors and the mode, and
  follow theme changes.
- Light themes: the wallpaper styles (Auto and the others, from matugen in light mode)
  plus a few well-known light themes. Not a light twin for every dark theme.

## Non-goals

- Qt apps (none in daily use; Dolphin isn't installed).
- Light versions of all nine dark presets.
- Scheduling (sunset switching).

## Anti-goals

- The island going light. The pill and everything that opens from it (theme, settings,
  wallpaper, launcher, control center panels) stay dark, like the iPhone's island.
- Losing the dark theme you had when you come back from light, or the other way round.

## Decisions

- **Island always dark.** In light mode the island uses a dark palette that matches the
  light theme: for a wallpaper style, matugen's dark scheme of the same style; for a
  light preset, the dark preset it belongs with (named in the preset).
- **Theme list per mode.** The theme panel shows the wallpaper styles, then the presets
  of the current mode. Dark keeps today's nine. Light gets a few: Catppuccin Latte
  (with Catppuccin), Rosé Pine Dawn (with Rosé Pine), Gruvbox Light (with Gruvbox),
  Tokyo Night Day (with Tokyo Night), Everforest Light (with Everforest).
- **Remembered per mode.** The saved state keeps the appearance and one chosen theme
  for each mode, so switching back restores it.
- **Two palettes.** `palette` stays what the island draws with (always dark).
  A new `appPalette` is what apps get: the light theme in light mode, the same as
  `palette` in dark mode. Terminal colors, Hyprland borders and GTK read `appPalette`.
- **Terminal in light mode:** background and text from the light palette; ANSI colors
  darker (lower lightness) so they read on a light background.
- **GTK:** install `adw-gtk-theme`. On every change set `gtk-theme` to `adw-gtk3` or
  `adw-gtk3-dark` and `color-scheme` to `prefer-light` or `prefer-dark`, and write
  `~/.config/gtk-3.0/gtk.css` and `~/.config/gtk-4.0/gtk.css` with libadwaita's named
  colors (`accent_color`, `window_bg_color`, `view_bg_color`, `headerbar_bg_color`,
  `card_bg_color`, `popover_bg_color`, matching `*_fg_color`s, `destructive_color`)
  from `appPalette`. Running GTK3 apps pick it up when the theme name is re-set; apps
  that don't reload take it on next start.
- **Control center tile:** "Dark mode", on when dark. To keep the grid even, Audio
  stops spanning two columns: row one is Network, Audio, Dark mode; row two is
  Bluetooth, Peace, Night Light.

## Approaches considered

1. **Light twin for every preset** — complete, but nine extra themes to tune and you
   said it isn't needed. Dropped.
2. **Light mode re-colors the island too** — simplest to build (one palette), but goes
   against the always-dark pill. Dropped.
3. **Chosen: dark island, separate app palette, a short light list.** Keeps the pill
   look, gives apps the right mode, and only five new presets.

## Left to the builder

- Exact colors of the five light presets (use each theme's published light palette).
- ANSI lightness values for light mode, checked by screenshot.
- Where the switch sits in the theme panel header.
