#!/usr/bin/env bash
# Sets up login through greetd, so boot goes straight into a smooth Quickshell login.
#
#   sudo ~/.config/quickshell/scripts/install-greeter.sh
#
# What it does:
#   1. installs greetd (the login daemon) and cage (a tiny compositor that shows one window);
#   2. copies this Quickshell config to /etc/greetd/quickshell, because greetd's
#      "greeter" user can't read your home folder;
#   3. at boot, logs you in automatically into Hyprland, which opens behind the
#      Quickshell lock screen: you type your password there, and unlocking fades
#      straight into the desktop, since one program draws both;
#   4. after you log out, shows the Quickshell login screen (greeter.qml) instead;
#   5. switches the login screen from ly to greetd. It takes effect at the next boot.
#
# Run it again after changing the look, to copy the new version over.
#
# The desktop starts before the password is typed and the lock screen covers it. If
# Quickshell failed to start at all, the desktop would be open; Hyprland can't know it
# was meant to be locked. Fine for a home PC; think twice for a laptop you carry around.
#
# To go back to ly:
#   sudo systemctl disable greetd && sudo systemctl enable ly@tty2
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "Run with sudo: sudo $0" >&2
    exit 1
fi

user="${SUDO_USER:?run this through sudo, so it knows which user logs in}"
source_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
target_dir=/etc/greetd/quickshell

echo "==> Installing greetd and cage"
pacman -S --needed --noconfirm greetd cage

echo "==> Copying $source_dir to $target_dir"
rm -rf "$target_dir"
mkdir -p "$target_dir"
cp -r "$source_dir"/. "$target_dir"/
chmod -R a+rX "$target_dir"

echo "==> Writing /etc/greetd/config.toml"
# The greeter user's home is /, which it can't write to, so Quickshell's cache and
# state go to /tmp instead. QT_WAYLAND_DISABLE_WINDOWDECORATION stops Qt from drawing
# its own title bar ("Quickshell") around the window, since cage draws none.
cat > /etc/greetd/config.toml <<EOF
# Written by $source_dir/scripts/install-greeter.sh
[terminal]
vt = 1

# At boot: log in automatically, starting behind the lock screen.
[initial_session]
command = "$target_dir/scripts/start-session.sh --locked"
user = "$user"

# After logging out: the Quickshell login screen.
[default_session]
command = "cage -s -m last -- env QS_GREETER_USER=$user QT_WAYLAND_DISABLE_WINDOWDECORATION=1 XDG_CACHE_HOME=/tmp/greeter-cache XDG_STATE_HOME=/tmp/greeter-state qs -p $target_dir/greeter.qml"
user = "greeter"
EOF

echo "==> Switching the login screen from ly to greetd"
systemctl disable ly@tty2.service || true
systemctl enable greetd.service

echo "==> Check (should say: greetd enabled, ly disabled)"
echo "greetd: $(systemctl is-enabled greetd.service)"
echo "ly:     $(systemctl is-enabled ly@tty2.service 2>/dev/null || true)"

echo
echo "Done. From the next boot you land on the lock screen; type your password there."
echo "If it doesn't, log in on another console (Ctrl+Alt+F3) and run:"
echo "  sudo systemctl disable greetd && sudo systemctl enable ly@tty2"
