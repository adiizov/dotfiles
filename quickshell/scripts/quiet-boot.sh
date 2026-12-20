#!/usr/bin/env bash
# Makes boot quiet, so the screen goes from the motherboard logo straight to the
# login screen without lines of text in between.
#
#   sudo ~/.config/quickshell/scripts/quiet-boot.sh
#
# What it changes in /etc/default/grub (a backup is saved next to it first):
#   - keeps the GRUB menu (it's where you choose which system to start), for 5 seconds;
#   - adds kernel options that hide systemd's status lines, udev messages and the
#     blinking text cursor (quiet and loglevel=3 are already there).
# Then it regenerates /boot/grub/grub.cfg. Takes effect at the next boot.
#
# To undo: sudo cp /etc/default/grub.before-quiet-boot /etc/default/grub && sudo grub-mkconfig -o /boot/grub/grub.cfg
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "Run with sudo: sudo $0" >&2
    exit 1
fi

grub=/etc/default/grub
backup=$grub.before-quiet-boot

if [[ ! -e $backup ]]; then
    cp "$grub" "$backup"
    echo "==> Saved the original to $backup"
fi

echo "==> Showing the GRUB menu for 5 seconds"
sed -i 's/^GRUB_TIMEOUT=.*/GRUB_TIMEOUT=5/' "$grub"
sed -i 's/^GRUB_TIMEOUT_STYLE=.*/GRUB_TIMEOUT_STYLE=menu/' "$grub"

echo "==> Adding quiet kernel options"
options="loglevel=3 quiet systemd.show_status=auto rd.udev.log_level=3 vt.global_cursor_default=0"
sed -i "s/^GRUB_CMDLINE_LINUX_DEFAULT=.*/GRUB_CMDLINE_LINUX_DEFAULT=\"$options\"/" "$grub"

grep -E '^GRUB_(TIMEOUT|TIMEOUT_STYLE|CMDLINE_LINUX_DEFAULT)=' "$grub"

echo "==> Regenerating /boot/grub/grub.cfg"
grub-mkconfig -o /boot/grub/grub.cfg

echo
echo "Done. Boot is quiet from the next restart."
