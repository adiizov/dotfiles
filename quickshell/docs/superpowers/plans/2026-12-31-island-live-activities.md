# Island live activities — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Turn the island's separate modes into one living surface: flashes, pill indicators, a notification queue, richer media, spring motion.

**Architecture:** A singleton `services/Activities.qml` owns the current flash and the derived
pill indicators; `Island.qml` reads it (flash replaces the "osd" mode). New services feed it
(`Keyboard`, `Privacy`, `Screenshot`, `Countdown`). Visual pieces live in `modules/island/`.

**Tech Stack:** Quickshell 0.3.2 (QML), Hyprland IPC, Pipewire, MPRIS, hyprshot.

**Spec:** `docs/superpowers/specs/2026-12-31-island-live-activities-design.md`

## Global Constraints

- Mode order: auth > panel > control > notification > expanded > flash > collapsed.
- Flashes never take the keyboard.
- All sizes/timeouts in `config/Theme.qml`, never inline magic numbers for island geometry.
- One commit per task, message prefix `Island:`.

## Testing

There is no QML test harness in this repo. Each task is verified by: the running `qs`
hot-reloads with no new errors/warnings in `qs log` (`qs log 2>&1 | tail -40`), then the
behaviour is triggered (IPC call, `wpctl`, `hyprctl switchxkblayout`, `notify-send`) and a
screenshot of the island area is checked (`grim -g "980,0 600 200" /tmp/...`, monitor DP-3).

## Review Focus

- Two notifications within a second: both shown, in order; "+1" visible on the first.
- Flash arriving while expanded/hovered: not shown over the expanded view, not lost to the queue — it's just skipped (same as the OSD today).
- Volume key held: one flash updating in place, no flicker between kinds.
- Pill width while the countdown ticks: constant (mono, fixed digits).
- Fullscreen workspace + notification: the island comes back for the pop-up, then hides again.

---

### Task 1: Activities service, generic flash, OSD migrated

**Files:** Create `services/Activities.qml`, `modules/island/FlashContent.qml`; modify `Island.qml`, `Theme.qml`; delete `OsdContent.qml`.

**Interfaces — produces:**
- `Activities.flash(spec: var)`: spec `{ kind: string, title: string, subtitle?: string, level?: real (0..1, -1 = none), muted?: bool, image?: url, icon?: string ("volume"|"brightness"|"text"|"mic"|...), glyph?: string, timeout?: int, onClicked?: function }`. Same `kind` replaces in place; any flash replaces the current one.
- `Activities.current: var` (spec or null), `Activities.dismiss()`.
- Volume/brightness changes call `Activities.flash({kind:"volume"|"brightness", level, muted})` from `Island.qml`'s existing connections (keeps the arming/suppress timers).

- [ ] Implement; `mode` returns `"flash"` where it returned `"osd"`; width `Theme.island.flashWidth` (260), height from `FlashContent.implicitHeight` (40 for level flashes, 56 with subtitle/image).
- [ ] Verify with `wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+` + screenshot.
- [ ] Commit.

### Task 2: Spring motion and self-sizing pill

**Files:** `Island.qml`, `CollapsedContent.qml`, `Theme.qml`, `components/SpringMotion.qml` (new).

- `SpringMotion` = `SpringAnimation { spring: Theme.motion.spring (3.5); damping: Theme.motion.damping (0.32); epsilon: 0.25 }` used for island width/height.
- Collapsed width = `max(Theme.island.collapsedWidth, collapsed.implicitWidth + 2*padding)`.
- Pill layout: `[left indicator] time [right indicator]`; left = 20 px cover while a track plays, right = equalizer; privacy dot and countdown come in later tasks via `Activities.indicators`.
- [ ] Verify: play/pause music, the pill grows/shrinks with a small overshoot; no errors.
- [ ] Commit.

### Task 3: Notification queue, actions, reply, swipe

**Files:** `Island.qml`, `NotificationPopup.qml`.

- Island keeps `popupQueue: list` ; `received` appends; the head shows; close/timeout shifts. `popupNotification` = head. Dismissed notifications (`closed` signal) are removed from the queue.
- Popup shows `+N` badge (N = queue length − 1), non-default `actions` as `TextButton`s, a reply field when `hasInlineReply` (clicking it makes the island `opened` so it gets the keyboard; Enter → `sendInlineReply(text)`).
- Horizontal drag > 80 px dismisses.
- [ ] Verify: `notify-send a; notify-send b` → a with +1, then b. `notify-send -A ok=OK x` → button.
- [ ] Commit.

### Task 4: Keyboard layout and privacy indicators

**Files:** `services/Keyboard.qml`, `services/Privacy.qml` (new), `Activities.qml`, `CollapsedContent.qml`.

- `Keyboard`: on `Hyprland.rawEvent` name `activelayout`, take the text after the last comma; flash `{kind:"layout", glyph: short code ("EN"/"RU", first two letters upper), title: full name}`. Ignore the first event after start.
- `Privacy.micInUse: bool` — any Pipewire node with `properties["media.class"] === "Stream/Input/Audio"`; `Privacy.micApps: string`. `Privacy.screencast: bool` from rawEvent `screencast` (data starts with "1").
- Pill: orange dot (mic) / red dot (screencast) at the left edge; flash once when each turns on.
- [ ] Verify: `hyprctl switchxkblayout all next`; `pw-record /dev/null` running → dot.
- [ ] Commit.

### Task 5: Screenshot flash

**Files:** `services/Screenshot.qml` (new), `../hypr/hyprland.lua`.

- IPC `screenshot taken(path: string)` → flash `{kind:"screenshot", image: path, title:"Screenshot", subtitle:"Copied · click to open", timeout: 4000, onClicked: xdg-open path}`.
- hyprshot binds get `-s` and `-- qs ipc call screenshot taken`.
- [ ] Verify: `qs ipc call screenshot taken ~/Pictures/Screenshots/<existing>.png`.
- [ ] Commit.

### Task 6: Timer / stopwatch

**Files:** `services/Countdown.qml` (new), `modules/controlcenter/TimerCard.qml` (new), `ControlCenter.qml`, `CollapsedContent.qml`.

- `Countdown`: `running`, `stopwatch: bool`, `remaining: int` (s), `elapsed`, `label: string` ("mm:ss"/"h:mm:ss"), `start(minutes)`, `startStopwatch()`, `stop()`. IPC target `timer`: `start(minutes: int)`, `stopwatch()`, `stop()`. On finish: flash `{kind:"timer", title:"Timer done", timeout: 30000}` and play `canberra-gtk-play -i complete` if present.
- TimerCard: chips 5 / 10 / 25 / 60 min + stopwatch; while running, the label and a stop button.
- Pill right indicator shows `Countdown.label` (mono) while running, instead of the equalizer.
- [ ] Verify: `qs ipc call timer start 1`.
- [ ] Commit.

### Task 7: Media — seek, player switch, cover tint

**Files:** `services/Media.qml`, `MediaSection.qml`.

- `Media.selected` index override; `Media.cyclePlayer()`; `Media.seek(fraction)` when `player.canSeek` (`player.position = fraction*length`). `Media.tint: color` from `ColorQuantizer { source: artUrl; depth: 2; rescaleSize: 64 }` (most saturated of the colors, fallback accent).
- Progress line: taller hit area, click/drag seeks; dots under the title when >1 players, click cycles.
- [ ] Verify with a playing player.
- [ ] Commit.

### Task 8: Calendar panel, fullscreen hide, Bluetooth flash

**Files:** `modules/calendar/CalendarPanel.qml` (new), `Island.qml`, `ClockSection.qml`, `IslandWindow.qml`, `services/BluetoothStatus.qml`.

- Clicking the clock → `Panels.open("calendar")`; month grid, today highlighted, arrows to change month; Theme.calendar sizes.
- IslandWindow: when its monitor's active workspace `hasFullscreen` and the island is collapsed, slide the island up out of view (y offset = −height − topMargin) and empty the mask; exclusive zone 0.
- Bluetooth: flash on a device's `connected` going true/false (name + "Connected"/"Disconnected", battery % if reported).
- [ ] Verify each.
- [ ] Commit.
