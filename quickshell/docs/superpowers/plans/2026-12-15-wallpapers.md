# Wallpapers and Color Themes Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Pick image or video wallpapers from the island (Super+W), with colors either chosen by hand or derived from the wallpaper, applied everywhere including a blurred-wallpaper lock screen.

**Architecture:** A `Wallpaper` service owns the current file and its still frame; Quickshell draws stills on a bottom-layer window and runs mpvpaper underneath for videos. A `ColorScheme` service picks the palette (preset, or matugen from the still) that `Theme.colors` binds to, and mirrors border colors to Hyprland. The picker is a new island panel mode like the launcher.

**Tech Stack:** Quickshell (QML, Qt 6), mpvpaper (AUR), matugen (extra), ffmpeg, Hyprland 0.57 Lua config.

**Spec:** `docs/superpowers/specs/2026-12-15-wallpapers-design.md`

## Global Constraints

- Wallpaper folder: `~/Pictures/Wallpapers`, top level only. Images: jpg, jpeg, png, webp. Videos: mov, mp4, webm, mkv.
- Picker opens with **Super+W**; arrows/mouse select, Enter/click applies, Esc closes.
- Videos: no sound, always looped, hardware decoding, paused while hidden.
- State persists in `Quickshell.statePath("wallpaper.json")`: `{ "path": string, "colorMode": string }`.
- Color mode is `"auto"` or a preset name; the first preset is today's teal palette, unchanged.
- Lock screen and curtain: same still, heavily blurred and darkened; plain `Theme.colors.island` when there is no wallpaper. The greetd login screen stays plain.
- Hyprland default wallpaper off: `force_default_wallpaper = 0`, `disable_hyprland_logo = true`.
- External commands always get argv lists, never a shell string with a path pasted in.
- Code stays readable and conventional (see project memory): one responsibility per file, comments say why.
- This config is not a git repository: "commit" steps are replaced by a clean `qs log` check.

## Review Focus

- The current wallpaper file is deleted or renamed: black background, current colors kept, no repeated log errors, file gone from the picker.
- File names with spaces, quotes or Cyrillic: thumbnails, mpvpaper and matugen all still work.
- matugen missing or failing in auto mode: palette stays as it was, nothing breaks.
- mpvpaper missing: a video wallpaper shows its still frame instead of nothing.
- A large ProRes MOV: frame extraction takes seconds; the picker stays responsive and shows a placeholder until the thumbnail exists.

---

## Verification (used by every task)

No test framework exists here; each task is verified by running the shell and looking.

- Restart: `qs kill; setsid -f qs -d` (never edit while it runs; never sed a running config).
- Log clean: `qs log | grep -iE "warn|error" | grep -v -e bluez -e ddcutil -e "load icon"` prints nothing new.
- Single instance: `qs list --all | grep -c Instance` prints `1`.
- Screenshot: `grim -s 0.5 <scratchpad>/x.png` and look at it.

### Task 1: Palettes and a switchable ColorScheme

**Files:**
- Create: `config/Palettes.qml` (singleton, data only)
- Create: `services/ColorScheme.qml` (singleton)
- Modify: `config/Theme.qml` (colors bind to `ColorScheme.palette`)

**Interfaces:**
- Produces: `Palettes.presets: var` — ordered list of `{ name: string, colors: { island, surface, surfaceHover, border, track, text, subtext, muted, accent, accentText, critical } }`; first is `"Teal"` with today's exact values from `Theme.qml`.
- Produces: `ColorScheme.mode: string` (`"auto"` or a preset name), `ColorScheme.palette: var` (one `colors` object), `ColorScheme.setMode(mode: string): void`, `ColorScheme.applyAuto(colors: var): void`.

- [ ] **Step 1:** Write `Palettes.qml` with Teal plus five dark presets: Rose, Amber, Violet, Ocean, Graphite. Each keeps the Teal structure: very dark `island`, slightly lighter `surface`/`surfaceHover`, readable `text`/`subtext`, one saturated `accent` with a dark `accentText`.
- [ ] **Step 2:** Write `ColorScheme.qml`: `mode` defaults to `"Teal"`; `palette` is the preset's colors, or the last auto palette when `mode === "auto"` (Teal until one exists). Persistence comes in Task 2.
- [ ] **Step 3:** In `Theme.qml`, each `colors.*` property becomes a binding to `ColorScheme.palette.*`; `shadow` stays fixed. Add `Behavior on <color>` with `ColorAnimation { duration: Theme.motion.duration }` so theme changes glide.
- [ ] **Step 4:** Verify: restart, log clean. Temporarily set `mode: "Rose"`, restart, screenshot the island hovered: rose accent. Set it back.

### Task 2: Wallpaper service, desktop background, Hyprland default off

**Files:**
- Create: `services/Wallpaper.qml` (singleton)
- Create: `modules/wallpaper/Background.qml` (bottom-layer window per screen)
- Modify: `shell.qml` (add `Background {}`), `services/ColorScheme.qml` (persist mode), `~/.config/hypr/hyprland.lua` (misc block)

**Interfaces:**
- Consumes: `ColorScheme.mode`, `ColorScheme.setMode`.
- Produces: `Wallpaper.folder: string`, `Wallpaper.path: string` ("" = none), `Wallpaper.isVideo: bool`, `Wallpaper.stillPath: string` (the image itself, or the cached frame of a video; "" while not ready), `Wallpaper.set(path: string): void`, `Wallpaper.isVideoFile(path: string): bool`, `Wallpaper.framePath(path: string): string` (cache path for a video's frame).
- Produces: one `FileView` + `JsonAdapter` on `Quickshell.statePath("wallpaper.json")` holding `path` and `colorMode`, owned by `Wallpaper`; `ColorScheme` reads/writes `colorMode` through it.

- [ ] **Step 1:** `Wallpaper.qml`: folder = `$HOME/Pictures/Wallpapers`; `set()` stores the path and saves state; if the file no longer exists on load (`FileView` of it fails), treat as "" (Review Focus 1).
- [ ] **Step 2:** `framePath(p)` = `<cache>/quickshell/wallpapers/<Qt.md5(p)>.jpg`, cache = `XDG_CACHE_HOME` or `$HOME/.cache`. A `Process` creates it when missing: `["ffmpeg", "-y", "-loglevel", "error", "-ss", "1", "-i", p, "-frames:v", "1", "-vf", "scale=1920:-2", out]` (argv list; Review Focus 2). Make the folder with `["mkdir", "-p", dir]` first. `stillPath` becomes the frame once the process exits 0.
- [ ] **Step 3:** `Background.qml`: `Variants` over screens, `PanelWindow` on `WlrLayer.Bottom`, all four anchors, `ExclusionMode.Ignore`, empty `mask`, keyboard none, namespace `quickshell-wallpaper`. Two stacked `Image`s (fillMode `PreserveAspectCrop`, `asynchronous: true`, `sourceSize` = screen size) crossfading over `Theme.motion.duration` when `stillPath` changes. Black when "".
- [ ] **Step 4:** Hyprland misc: `force_default_wallpaper = 0`, `disable_hyprland_logo = true`; `background_color` black if the option exists in 0.57 (check `hyprctl getoption misc:background_color`).
- [ ] **Step 5:** Verify: put `wallhaven-6l7wp7.jpg` in state (via a temporary `Wallpaper.set` call), restart, screenshot: clouds behind windows. Set it to the other image: crossfade. Rename the file away, restart: black, log clean, rename back.

### Task 3: Video wallpapers through mpvpaper

**Files:**
- Modify: `services/Wallpaper.qml` (mpvpaper process), `modules/wallpaper/Background.qml` (hide still over a playing video)

**Interfaces:**
- Consumes: `Wallpaper.path`, `Wallpaper.isVideo`, `Wallpaper.stillPath`.
- Produces: `Wallpaper.videoPlaying: bool` — true once mpvpaper has started for the current video.

- [ ] **Step 1:** A `Process` runs while `isVideo`: `["mpvpaper", "-p", "-o", "no-audio loop-file=inf hwdec=auto-safe panscan=1.0", "*", path]`. Check `mpvpaper --help` for the auto-pause flag and output wildcard in the installed version and adjust. Changing `path` restarts it; leaving video stops it.
- [ ] **Step 2:** `videoPlaying` turns true ~500 ms after start (mpvpaper prints nothing reliable). The still in `Background` fades out only when `videoPlaying`, and fades in before mpvpaper stops, so image↔video changes crossfade through the still.
- [ ] **Step 3:** If `mpvpaper` is not on PATH (check once with `["sh", "-c", "command -v mpvpaper"]`), never start it and keep the still visible (Review Focus 4).
- [ ] **Step 4:** Verify: put a short MOV/MP4 in the folder, set it, screenshot: video frame on desktop; `top -b -n1 | grep mpvpaper` shows low CPU; open a fullscreen window and confirm mpvpaper is paused (CPU near 0). Switch back to an image: crossfade, mpvpaper gone (`pgrep mpvpaper` empty).

### Task 4: Wallpaper picker in the island

**Files:**
- Create: `modules/wallpaper/WallpaperPicker.qml`, `modules/wallpaper/WallpaperTile.qml`, `modules/wallpaper/ColorModeRow.qml`
- Modify: `config/Theme.qml` (new `picker` group), `services/Panels.qml` (IPC target `wallpaper`), `modules/island/Island.qml` (panel `"wallpaper"` mode size + child), `modules/island/IslandWindow.qml` (`wantsKeyboard` includes it), `~/.config/hypr/hyprland.lua` (Super+W bind)

**Interfaces:**
- Consumes: `Wallpaper.folder/path/set/isVideoFile/framePath`, `ColorScheme.mode/setMode`, `Palettes.presets`, `Panels.current/close`.
- Produces: IPC `qs ipc call wallpaper toggle|open|close`.

- [ ] **Step 1:** `Theme.picker`: `columns: 4`, `tileWidth: 150`, `tileHeight: 84`, `tileRadius: 12`, `spacing: 10`, `padding: 12`, `radius: 28`, `maxRows: 3`; picker width derives from columns, tile width, spacing and padding.
- [ ] **Step 2:** `WallpaperPicker`: header row with title "Wallpapers" and `ColorModeRow`; a scrollable grid from `FolderListModel` on `Wallpaper.folder` with the extension filters from Global Constraints, folders hidden, sorted by name. Keyboard: arrows move, Enter applies and keeps the picker open, Esc closes. The current wallpaper's tile has the accent border. Empty folder: one line "Put images or videos in ~/Pictures/Wallpapers".
- [ ] **Step 3:** `WallpaperTile`: `SmoothRectangle`-clipped thumbnail (image itself, or `framePath` for videos, generated on demand through `Wallpaper`; placeholder `Theme.colors.surface` until it exists — Review Focus 5), a small ▶ badge for videos, selected/hover states like `AppRow`.
- [ ] **Step 4:** `ColorModeRow`: an "Auto" pill plus one dot per preset in its accent color; the active one is ringed; click calls `ColorScheme.setMode`.
- [ ] **Step 5:** Wire Panels, Island mode sizing (width from `Theme.picker`, height from visible rows), IslandWindow keyboard, and `hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("qs ipc call wallpaper toggle"))`.
- [ ] **Step 6:** Verify: `qs ipc call wallpaper open`, screenshot the grid with both images and any video badge; arrow + Enter switches wallpaper; clicking a preset dot recolors the island; Esc closes.

### Task 5: Auto colors with matugen and Hyprland borders

**Files:**
- Modify: `services/ColorScheme.qml` (matugen run + mapping + Hyprland sync)
- Modify: `~/.config/hypr/hyprland.lua` (load generated colors)

**Interfaces:**
- Consumes: `Wallpaper.stillPath`, `ColorScheme.applyAuto`.
- Produces: `~/.config/hypr/colors.lua` returning `{ active = "rgba(...)", inactive = "rgba(...)" }`.

- [ ] **Step 1:** In auto mode, whenever `stillPath` changes and is non-empty, run matugen in dry-run JSON mode on it for a dark scheme (confirm the exact flags with `matugen --help` in the installed version) and parse stdout.
- [ ] **Step 2:** Map Material roles to Theme: island ← `surface_container_lowest`, surface ← `surface_container`, surfaceHover ← `surface_container_high`, border ← `outline_variant`, track ← `surface_container_highest`, text ← `on_surface`, subtext ← `on_surface_variant`, muted ← `outline_variant`, accent ← `primary`, accentText ← `on_primary`, critical ← `error`. Non-zero exit or unparsable output: log once, keep the palette (Review Focus 3).
- [ ] **Step 3:** On every palette change write `colors.lua` (active = accent, inactive = border at ~67% alpha) and apply live with `["hyprctl", "eval", "hl.config({ general = { col = { active_border = ..., inactive_border = ... } } })"]`. In `hyprland.lua`, read `colors.lua` with `pcall(dofile, ...)` and fall back to today's colors if it is missing.
- [ ] **Step 4:** Verify: set mode Auto, switch between the two images: island accent and window borders change to match each (sunset → warm, watercolor → muted). For the failure path, feed matugen a non-image path once and check: one log line, palette unchanged.

### Task 6: Blurred wallpaper behind the lock screen and curtain

**Files:**
- Create: `modules/lock/LockBackground.qml`
- Modify: `modules/lock/LockSurface.qml`, `modules/lock/Curtain.qml` (both use `LockBackground` instead of color + `ScreenGlow`)

**Interfaces:**
- Consumes: `Wallpaper.stillPath`.
- Produces: `LockBackground` — an `Item` filling its parent.

- [ ] **Step 1:** `LockBackground`: `Theme.colors.island` base; when `stillPath` is set, an `Image` (`PreserveAspectCrop`, `sourceSize` at half screen size) with `layer.enabled` + `MultiEffect { blurEnabled: true; blur: 1.0; blurMax: 64 }`, then a `Theme.colors.island` rectangle at opacity 0.55, then `ScreenGlow`. Blur is static (no animated properties), so it's computed once.
- [ ] **Step 2:** `LockSurface` and `Curtain` both use it, so the curtain↔lock swap stays invisible.
- [ ] **Step 3:** Verify with the self-unlocking test from the lock work (temporary `test-lock.qml` at the config root: lock at 1 s, `Lock.unlock()` at 3 s; delete it after): screenshot while locked shows blurred wallpaper with clock and pill; brightness sampled per frame across unlock rises smoothly with no dip (same `grim -t ppm` method as before). With a video wallpaper: blurred frame.

## Before starting

The user installs the two tools (not done by the agent):

```bash
sudo pacman -S matugen
yay -S mpvpaper
```

Tasks 1, 2, 4 and 6 work without them; Task 3 needs mpvpaper, Task 5 needs matugen.
