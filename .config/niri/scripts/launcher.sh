#!/bin/bash
# App launcher (J9133 style-2). Pressing the key again closes it.
pkill -x rofi && exit 0
exec rofi -show drun -theme ~/.config/niri/rofi/launcher.rasi
