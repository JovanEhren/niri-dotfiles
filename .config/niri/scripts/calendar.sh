#!/bin/bash
# Calendar popup for the niri waybar clock (rofi). Click the clock again to close it.
# Buttons: previous month / today / next month. Today is highlighted in the wallpaper colour.

pkill -x rofi && exit 0
offset=0
accent=$(sed -n 's/^ *selected: *\(#[0-9a-fA-F]*\);.*/\1/p' ~/.config/niri/rofi/colors.rasi)

while :; do
    grid=$(python3 -I - "$offset" "${accent:-#ffffff}" <<'PY'
import calendar, datetime, html, sys
off, accent = int(sys.argv[1]), sys.argv[2]
today = datetime.date.today()
m = today.month - 1 + off
y, m = today.year + m // 12, m % 12 + 1
W = 4                                   # characters per day column (roomier than cal's 3)
title = datetime.date(y, m, 1).strftime("%B %Y")
head = "".join(d.rjust(W) for d in ("Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"))
rows = []
weeks = calendar.Calendar(calendar.MONDAY).monthdayscalendar(y, m)
weeks += [[0] * 7] * (6 - len(weeks))  # always 6 rows so every month is the same size
for week in weeks:
    cells = []
    for d in week:
        txt = (str(d) if d else "").rjust(W)
        if d and (y, m, d) == (today.year, today.month, today.day):
            pad, num = txt[:-len(str(d))], str(d)
            txt = f"{pad}<span foreground='{accent}'><b><u>{num}</u></b></span>"
        cells.append(txt)
    rows.append("".join(cells))
gap = "\n<span size='60%'> </span>\n"    # thin spacer line between weeks
print(f"<b>{html.escape(title)}</b>" + gap + f"<span alpha='60%'>{head}</span>" + gap + gap.join(rows))
PY
)
    choice=$(printf '  Prev\n Today\nNext  \n' | rofi -dmenu -markup -mesg "$grid" -theme ~/.config/niri/rofi/calendar.rasi -no-custom -selected-row 1) || exit 0
    [ -n "$choice" ] || exit 0   # closed from outside (clock clicked again, other menu opened)
    case "$choice" in
        *Prev*)  offset=$((offset - 1)) ;;
        *Next*)  offset=$((offset + 1)) ;;
        *Today*) offset=0 ;;
    esac
done
