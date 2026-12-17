#!/bin/bash
# Clipboard history (cliphist). Pressing the key again closes it.
pkill -x rofi && exit 0
cliphist list | rofi -dmenu -i -p "clipboard" -theme ~/.config/niri/rofi/clipboard.rasi | cliphist decode | wl-copy
