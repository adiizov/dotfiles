# Island: live activities and polish — design

## Intent

The island today is a set of separate modes (pill, OSD, notification, expanded view,
panels), each wired by hand in `Island.qml`. The goal is for it to feel like one
coherent, living thing, the way the iPhone island does: whatever is happening right now
(music, a timer, the mic in use, a layout switch, a screenshot) shows up on the island
in one consistent way, and the island moves like a single object.

Approved by the user on 2026-12-31 ("так и сделаем всё"), on a new branch.

## Goals

1. **Live activities.** One service, `Activities`, through which any part of the shell
   puts something on the island, in two shapes:
   - **flash**: a short, self-dismissing bubble (icon, title, optional subtitle, optional
     level bar, optional thumbnail). Newest flash replaces the current one. The
     volume/brightness OSD becomes a flash.
   - **ongoing indicators** on the pill's sides, derived from state: cover thumbnail and
     equalizer while music plays, the timer countdown while it runs, a privacy dot while
     the mic is recorded or the screen is shared.
   The pill sizes itself to its content instead of fixed widths.
2. **Activities on top of it:** keyboard layout switch (EN/RU flash), mic-in-use and
   screencast dot, screenshot flash with a thumbnail (click opens it), timer/stopwatch
   with presets (pill countdown; a flash that stays when it rings), Bluetooth device
   connected/disconnected flash.
3. **Notifications:** a queue instead of overwrite, with a "+N" counter; the
   notification's extra actions as buttons; inline reply when the app supports it;
   swipe sideways to dismiss.
4. **Media in the expanded view:** click/drag on the progress line to seek (when the
   player can seek); switching between several players; the progress line and
   equalizer tinted from the cover art.
5. **Motion:** the island's size follows a spring with a little overshoot, so every
   morph reads as one physical object; content swaps with a short fade + scale.
6. **Small things:** clicking the clock in the expanded view opens a month calendar
   panel; the island slides away on a workspace with a fullscreen window (unless
   something was opened, or a notification/flash comes in).

## Non-goals

- Keyboard navigation inside the hover-only expanded view (it never has focus).
- Caps Lock indicator (Hyprland sends no event for it).
- Grouping notifications by app inside the pop-up (the control center's list owns that).

## Anti-goals

- Anything that makes the pill jumpy: content in the pill must not reflow every second
  (the countdown uses the mono font, fixed width).
- Flashes stealing focus or the keyboard: flashes are passive, like the OSD today.
- Losing a notification because another came right after it.

## Approaches considered

- **A. Central `Activities` service + generic flash view (chosen).** One place decides
  what the island shows; new activities are a call to `Activities.flash({...})` or a new
  derived indicator. Keeps `Island.qml` from growing a mode per feature.
- **B. A new island mode per feature** (as today). Simple per feature, but `Island.qml`
  grows a mode, width, height and timer each time, and features can't share a look.
- **C. A plugin-like list of activity components** each with compact/expanded
  delegates. Most flexible, but too much machinery for a personal shell.

## Mode order

auth > panel > control > notification > expanded > flash > collapsed
(flash sits where the OSD sits today).

## Wiring

- Layout: `Hyprland.rawEvent`, event `activelayout` ("keyboard,Layout name").
- Screencast: `Hyprland.rawEvent`, event `screencast` ("1,0" / "0,0").
- Mic in use: Pipewire stream nodes with `media.class` = `Stream/Input/Audio`.
- Screenshot: hyprshot runs silently (`-s`) and then `qs ipc call screenshot taken <path>`.
- Timer: `qs ipc call timer start <minutes>` / `stop` / `stopwatch`, plus presets in the
  control center.
- Fullscreen: `Hyprland.focusedMonitor.activeWorkspace.hasFullscreen`, per screen.

## Left to the builder

Exact sizes, icons, timeouts, spring constants — tuned in `Theme.qml` by eye.

## Revision (2026-12-31, after trying it)

Feedback: the spring felt jittery (back to the standard curve); every panel needs a back
arrow (done: `Panels.back`). The user picked from mockups:

- **Expanded view sides: "live slots".** The clock stays in the middle. Left: the thing
  you're doing now — music playing > a running timer > paused music > the Arch tile
  (power menu). Right: round quick buttons — mic mute, Peace, volume (click mutes,
  scroll changes), and one that opens the control center (the old volume tile did that).
- **Timer: its own panel with a dial.** A ring shows the minutes set (idle) or the time
  left (running); scroll on it changes the minutes, presets 5/10/25/60, a stopwatch chip,
  Start/Stop. The pill shows a small ring + the time. The control center's timer card
  becomes one row that opens the panel. `qs ipc call timer panel`.
- **Screenshots: a picker panel.** Area / Window / Screen tiles, delay 0/3/5 s, "Clipboard
  only". Opened with Print (and `qs ipc call screenshot panel`). After a capture the
  flash gets buttons: Open, Copy path, Delete (to trash).

Labels stay in English like the rest of the shell.
