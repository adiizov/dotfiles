#!/bin/sh
# Starts the desktop session (Hyprland). greetd runs it:
#   - at boot, as an automatic login with --locked: the desktop starts behind the
#     Quickshell lock screen, so the password is asked there and unlocking fades
#     straight into the desktop;
#   - from the login screen (modules/greeter/Greeter.qml) after logging out,
#     once the password is accepted.
#
# Usage: start-session.sh [--locked]

if [ "$1" = "--locked" ]; then
    # Quickshell locks the screen as soon as it starts when this file exists
    # (see services/Lock.qml). XDG_RUNTIME_DIR is wiped at logout, so it can't go stale.
    echo locked > "$XDG_RUNTIME_DIR/quickshell-locked"
fi

# Between greetd handing over and Hyprland drawing its first frame, the screen briefly
# shows the text console underneath, with whatever boot messages are still on it.
# Wiping it first (and hiding the cursor) makes that moment plain black instead.
printf '\033[2J\033[3J\033[H\033[?25l'

# Hyprland's own console output (its ASCII logo and startup lines) is dropped for the same
# reason; it keeps its full log in $XDG_RUNTIME_DIR/hypr anyway.
exec start-hyprland >/dev/null 2>&1
