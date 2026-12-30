#!/bin/sh
# Called by hyprshot after it saves a screenshot (see hyprland.lua): shows it on the island.
exec qs ipc call screenshot taken "$1"
