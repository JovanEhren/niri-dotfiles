#!/bin/bash
# niri desktop pieces (replaces noctalia): wallpaper, waybar, swaync, hypridle, polkit agent, clipboard history.
# Usage: shell.sh start | restart
W=~/.config/niri/waybar

start_bar() {
    setsid -f waybar -c "$W/config.jsonc" -s "$W/style.css" >/dev/null 2>&1
}

case "$1" in
    start)
        ~/.config/niri/scripts/wallpaper.sh restore
        start_bar
        pgrep -x swaync >/dev/null || setsid -f swaync >/dev/null 2>&1
        pgrep -x hypridle >/dev/null || setsid -f hypridle -c ~/.config/niri/hypridle.conf >/dev/null 2>&1
        pgrep -f polkit-gnome-authentication-agent-1 >/dev/null || setsid -f /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 >/dev/null 2>&1
        pgrep -f 'wl-paste --type text --watch cliphist' >/dev/null || setsid -f wl-paste --type text --watch cliphist store
        pgrep -f 'wl-paste --type image --watch cliphist' >/dev/null || setsid -f wl-paste --type image --watch cliphist store
        ;;
    restart)
        pkill -x waybar; pkill -x swaync; sleep 0.5
        start_bar
        setsid -f swaync >/dev/null 2>&1
        ;;
    *) echo "usage: $0 start | restart" >&2; exit 1 ;;
esac
