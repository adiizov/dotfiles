# Light and Dark Appearance Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** One dark/light switch that recolors app windows (GTK), the terminal and window borders, while the island stays dark.

**Architecture:** `ColorScheme` gains an `appearance` and a second palette: `palette` (what the island draws with, always dark) and `appPalette` (what the terminal, Hyprland borders and GTK get). Light themes are the wallpaper styles made by matugen in light mode plus five light presets in `Palettes`, each naming the dark preset the island uses meanwhile. The theme panel lists the current appearance's themes; the control center gets a "Dark mode" tile.

**Tech Stack:** Quickshell 0.3 (QML), matugen 4.2, Ghostty 1.4, Hyprland (Lua config), adw-gtk-theme 6.5, gsettings.

**Spec:** `docs/superpowers/specs/2026-12-20-light-dark-appearance-design.md`

## Global Constraints

- The island and everything opening from it stay dark in both appearances.
- Light presets: Catppuccin Latte (with Catppuccin), Rosé Pine Dawn (with Rosé Pine), Gruvbox Light (with Gruvbox), Tokyo Night Day (with Tokyo Night), Everforest Light (with Everforest). Colors from each theme's published light palette.
- The theme chosen in each appearance is remembered separately.
- IPC: `qs ipc call theme appearance dark|light|toggle`.
- Tile title "Dark mode", on when dark. Grid: Network, Audio, Dark mode / Bluetooth, Peace, Night Light.
- GTK: `gtk-theme` `adw-gtk3` / `adw-gtk3-dark`; `color-scheme` `prefer-light` / `prefer-dark`; `~/.config/gtk-3.0/gtk.css` and `~/.config/gtk-4.0/gtk.css` from `appPalette`.
- No automated QML tests: `qmltestrunner` exits silently in this environment. Each task is verified on the running shell (`qs ipc`, `qs log`, generated files, `grim` screenshots).

## Review Focus

- Existing saved state `{ "mode": "wallpaper:tonal-spot" }` (no appearance): must load as dark with that theme, not reset to the default. (Task 2, step 4.)
- Switching to light before matugen's light palettes are ready (no wallpaper, or first start): must fall back to the first light preset, never show dark colors in light mode or a blank theme. (Task 2, step 5.)
- Choosing a light preset, then going dark and back: the light preset comes back, and the dark theme is the one from before. (Task 2, step 6.)
- The greeter/lock (`greeter.qml`, run under cage) loads `ColorScheme` too: it must not write GTK settings or files. (Task 3, step 4.)
- Changing the wallpaper while in light mode: the light styles and the island's dark styles both update. (Task 2, step 7.)

---

### Task 1: Light presets in Palettes

**Files:**
- Modify: `config/Palettes.qml`

**Interfaces:**
- Produces: `Palettes.lightPresets: var` — list of `{ name: string, dark: string, colors: <11 roles> }`; `Palettes.presetsFor(appearance: string): var` (dark → `presets`, light → `lightPresets`); `Palettes.find(name)` searches both lists.

- [ ] **Step 1: Add `lightPresets` with the five themes**, every color role filled. In light themes `island` is the base background (lightest), `surface` one step darker, `surfaceHover` another, `text` dark, `accentText` light-on-accent. E.g. Catppuccin Latte: island `#eff1f5`, surface `#e6e9ef`, surfaceHover `#dce0e8`, border `#bcc0cc`, track `#ccd0da`, text `#4c4f69`, subtext `#6c6f85`, muted `#9ca0b0`, accent `#8839ef`, accentText `#eff1f5`, critical `#d20f39`.
- [ ] **Step 2: Add `presetsFor()` and widen `find()`.**
- [ ] **Step 3: Verify** — `qs log | tail` shows `Configuration Loaded` and no QML error after the save.
- [ ] **Step 4: Commit** — `git commit -m "Palettes: five light themes" -- config/Palettes.qml`

### Task 2: Appearance and two palettes in ColorScheme

**Files:**
- Modify: `services/ColorScheme.qml`

**Interfaces:**
- Consumes: `Palettes.lightPresets`, `Palettes.presetsFor()`, `Palettes.find()`.
- Produces:
  - `appearance: string` ("dark" | "light"), `isLight: bool`
  - `mode: string` — the theme of the current appearance
  - `palette: var` — island colors, always dark
  - `appPalette: var` — app colors of the current appearance
  - `paletteFor(someMode: string): var` — the app palette that mode gives in the current appearance, or null (theme cards use it)
  - `setMode(newMode: string)`, `setAppearance(value: string)`, `toggleAppearance()`
  - IPC `theme.appearance(value: string)` with `dark|light|toggle`

- [ ] **Step 1: State.** JsonAdapter keeps `appearance`, `darkMode`, `lightMode`. Old `mode` is read as `darkMode` when `darkMode` is empty. Default light mode: `wallpaper:tonal-spot` if its light palette exists, else `Palettes.lightPresets[0].name`.
- [ ] **Step 2: matugen both ways.** The queue holds `{ variant, scheme }` pairs for `dark` and `light`; results go to `wallpaperPalettes` (dark) and `lightWallpaperPalettes` (light). `--mode` takes the pair's scheme.
- [ ] **Step 3: Palettes.** `appPalette` = light palette of `lightMode` when light, else dark palette of `darkMode`. `palette` (island) = in dark the same; in light, for `wallpaper:<id>` the dark palette of that id, for a preset `Palettes.find(preset.dark).colors`; fallback `Palettes.presets[0].colors`. Borders and terminal colors read `appPalette`.
- [ ] **Step 4: Verify migration** — with the saved `{ "mode": "wallpaper:tonal-spot" }`, after reload the terminal colors file and `hypr/colors.lua` are identical to copies taken before the change (`diff` prints nothing).
- [ ] **Step 5: Verify light fallback** — `qs ipc call theme appearance light` right after `qs kill; qs -d` (before matugen finishes): `~/.config/ghostty/colors.ghostty` has a light `background` (luminance > 0.7), never dark.
- [ ] **Step 6: Verify memory** — `theme set "Gruvbox Light"`, `appearance dark`, `appearance light`: colors file background is Gruvbox Light's `#fbf1c7`; going dark gives the earlier dark theme's background.
- [ ] **Step 7: Verify wallpaper change in light** — pick another wallpaper (Super+W) in light with `wallpaper:tonal-spot`: colors file background changes and the island stays dark (screenshot).
- [ ] **Step 8: Terminal light colors.** In light, ANSI hues at lightness 0.42 (normal) / 0.34 (bright), saturation 0.72; color 0 = `subtext`, 7 = `border`, 8 = `subtext` tinted 30% toward `island`, 15 = `muted`. Check by screenshot of the color demo (`scratchpad/demo.fish`) in light: every color readable on the background.
- [ ] **Step 9: Commit** — `git commit -m "ColorScheme: light and dark appearance" -- services/ColorScheme.qml`

### Task 3: GTK follows the theme

**Files:**
- Modify: `services/ColorScheme.qml`
- System: `sudo pacman -S --needed adw-gtk-theme` (user types the password)

**Interfaces:**
- Consumes: `appPalette`, `isLight` from Task 2.
- Produces: `gtkCss: string`; `applyGtk()`.

- [ ] **Step 1: Install adw-gtk-theme** in the user's terminal tab; `ls /usr/share/themes` lists `adw-gtk3` and `adw-gtk3-dark`.
- [ ] **Step 2: `gtkCss`** — `@define-color` lines: `accent_color`/`accent_bg_color` = accent, `accent_fg_color` = accentText, `window_bg_color` = surface, `window_fg_color` = text, `view_bg_color` = island, `view_fg_color` = text, `headerbar_bg_color` = surface, `headerbar_fg_color` = text, `sidebar_bg_color` = island, `sidebar_fg_color` = text, `card_bg_color` = surfaceHover, `card_fg_color` = text, `popover_bg_color` = surface, `popover_fg_color` = text, `dialog_bg_color` = surface, `dialog_fg_color` = text, `destructive_color`/`destructive_bg_color` = critical, `borders` = border.
- [ ] **Step 3: `applyGtk()`** on `gtkCss` change and at start: writes both css files (blocking), sets `color-scheme` and `gtk-theme` via `gsettings`. To make running GTK3 apps re-read the css, set `gtk-theme` to the other variant first, then the right one.
- [ ] **Step 4: Verify** — only inside Hyprland (guarded like `applyBorders`): `grep -c define-color ~/.config/gtk-4.0/gtk.css` ≥ 18; `gsettings get … gtk-theme` is `'adw-gtk3-dark'`; open Nemo (`nemo &`), screenshot: dark, accent from the theme. `appearance light`: Nemo light, screenshot.
- [ ] **Step 5: Commit** — `git commit -m "GTK apps follow the theme and appearance" -- services/ColorScheme.qml`

### Task 4: Switches: theme panel and control center

**Files:**
- Modify: `modules/theme/ThemePicker.qml`, `components/PanelHeader.qml`, `modules/controlcenter/QuickToggles.qml`
- Create: `components/icons/ContrastIcon.qml`

**Interfaces:**
- Consumes: `ColorScheme.appearance`, `isLight`, `setAppearance()`, `toggleAppearance()`, `Palettes.presetsFor()`.
- Produces: `PanelHeader` default property `actions` (items placed on the right, before `note`); `ContrastIcon { color }` — a circle outline with its right half filled.

- [ ] **Step 1: ThemePicker choices** = wallpaper styles + `Palettes.presetsFor(ColorScheme.appearance)`; re-run `onShownChanged` positioning when appearance changes.
- [ ] **Step 2: Header switch** — two `TextButton`s "Dark" / "Light" in the header, `primary` on the active one; clicking calls `setAppearance`. Keyboard: `D` / `L` keys in the grid.
- [ ] **Step 3: ContrastIcon and tile** — `ToggleTile { title: "Dark mode"; subtitle: active ? "On" : "Off"; active: !ColorScheme.isLight; onClicked: ColorScheme.toggleAppearance() }` after Audio; Audio's `Layout.columnSpan` removed.
- [ ] **Step 4: Verify** — screenshots of the theme panel (Super+T) in both appearances: light lists 5 styles + 5 light presets; control center grid is two even rows of three; clicking the tile flips Nemo and the terminal.
- [ ] **Step 5: Commit** — `git commit -m "Dark mode switch in the theme panel and control center" -- modules/theme/ThemePicker.qml components/PanelHeader.qml modules/controlcenter/QuickToggles.qml components/icons/ContrastIcon.qml`
