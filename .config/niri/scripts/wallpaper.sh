#!/bin/bash
# Wallpaper switcher for niri (swaybg + rofi), using ~/wallpapers.
# Usage: wallpaper.sh pick | random | set <file> | restore
#
# The choice is a symlink (~/.cache/niri-wallpaper/current) that hyprlock also uses.
# Each change recolours waybar, rofi, hyprlock, swaync and niri borders with matugen.

DIR="$HOME/wallpapers"
CACHE="$HOME/.cache/niri-wallpaper"
CURRENT="$CACHE/current"
THUMBS="$CACHE/thumbs"
mkdir -p "$THUMBS"

list_walls() {
    find "$DIR" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | sort
}

show() {
    pkill -x swaybg
    setsid -f swaybg -i "$1" -m fill >/dev/null 2>&1
}

# Same rule as the Hyprland script: black-and-white wallpaper -> monochrome, otherwise vibrant.
theme() {
    local file="$1" pct scheme
    pct=$(ffmpeg -v error -i "file:$file" -vf scale=96:54 -frames:v 1 -f rawvideo -pix_fmt rgb24 - </dev/null 2>/dev/null |
          python3 -I -c '
import sys
d = sys.stdin.buffer.read(); n = len(d) // 3
print(0 if n == 0 else int(100 * sum(max(d[3*i:3*i+3]) - min(d[3*i:3*i+3]) > 40 for i in range(n)) / n))')
    if [ "${pct:-0}" -lt 1 ]; then scheme=scheme-monochrome; else scheme=scheme-vibrant; fi
    matugen image "$file" -t "$scheme" -m dark --source-color-index 0 -q </dev/null
}

apply() {
    local file="$1"
    [ -f "$file" ] || { notify-send "Wallpaper" "Not found: $file"; exit 1; }
    ln -sfn "$file" "$CURRENT"
    show "$file"
    theme "$file"
}

thumb_for() {
    local file="$1" t
    t="$THUMBS/$(printf '%s' "$file" | md5sum | cut -c1-16).png"
    [ -f "$t" ] || vipsthumbnail "$file" --size 320x180 -o "$t" </dev/null 2>/dev/null
    printf '%s' "$t"
}

case "$1" in
    pick)
        mapfile -t walls < <(list_walls)
        [ ${#walls[@]} -gt 0 ] || { notify-send "Wallpaper" "No images in $DIR"; exit 1; }
        idx=$(
            for w in "${walls[@]}"; do
                printf '%s\0icon\x1f%s\n' "$(basename "$w")" "$(thumb_for "$w")"
            done | rofi -dmenu -i -format i -show-icons -p "wallpaper" \
                        -theme ~/.config/niri/rofi/wallpaper-picker.rasi
        ) || exit 0
        [[ "$idx" =~ ^[0-9]+$ ]] && apply "${walls[$idx]}"
        ;;
    random)
        cur=$(readlink "$CURRENT" 2>/dev/null)
        file=$(list_walls | grep -vxF "$cur" | shuf -n 1)
        [ -n "$file" ] && apply "$file"
        ;;
    set)
        apply "$(realpath "$2")"
        ;;
    restore)
        # on login: show the last choice and regenerate colours
        [ -e "$CURRENT" ] || ln -sfn "$(list_walls | head -n 1)" "$CURRENT"
        file=$(readlink -f "$CURRENT")
        show "$file"
        theme "$file"
        ;;
    *)
        echo "usage: $0 pick | random | set FILE | restore" >&2; exit 1 ;;
esac
