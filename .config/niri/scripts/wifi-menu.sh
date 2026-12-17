#!/bin/bash
# Wi-Fi dropdown for the niri waybar (NetworkManager + rofi). Port of ~/.config/hypr/scripts/wifi-menu.sh.
# Lists nearby networks; pick one to connect (asks for a password if needed),
# pick the connected one to disconnect. Clicking the icon again closes it.

pkill -x rofi && exit 0
THEME=~/.config/niri/rofi/dropdown.rasi

menu() {  # $1 = prompt, extra rofi options after it; reads items on stdin
    local prompt="$1"; shift
    rofi -dmenu -i -p "$prompt" -theme "$THEME" -no-custom "$@"
}

if [ "$(nmcli radio wifi)" != "enabled" ]; then
    choice=$(printf '󰖩  Turn Wi-Fi on\n󰒓  Network settings\n' | menu "Wi-Fi is off") || exit 0
    case "$choice" in
        *"Turn Wi-Fi on")    nmcli radio wifi on && notify-send -i network-wireless "Wi-Fi" "Turned on" ;;
        *"Network settings") nm-connection-editor & ;;
    esac
    exit 0
fi

# One line per SSID (connected first, then strongest). nmcli -t escapes ":" inside SSIDs as "\:".
mapfile -t rows < <(nmcli -t -f IN-USE,SSID,SECURITY,SIGNAL dev wifi list --rescan no 2>/dev/null | python3 -I -c '
import sys, re
seen, out = set(), []
for line in sys.stdin:
    parts = re.split(r"(?<!\\):", line.rstrip("\n"))
    if len(parts) < 4: continue
    inuse, ssid, sec, sig = parts[0], parts[1].replace("\\:", ":"), parts[2], parts[3]
    if not ssid or ssid in seen: continue
    seen.add(ssid)
    out.append((inuse == "*", int(sig or 0), ssid, sec not in ("", "--")))
out.sort(key=lambda r: (not r[0], -r[1]))
icons = ["󰤯", "󰤟", "󰤢", "󰤥", "󰤨"]
for used, sig, ssid, secure in out:
    print("\t".join([ "1" if used else "0", "1" if secure else "0", ssid,
          icons[min(sig // 20, 4)] + "  " + ssid + ("  󰌾" if secure else "") + ("  󰄬" if used else "") ]))
')

declare -A ssid_of used_of secure_of
lines=()
for r in "${rows[@]}"; do
    IFS=$'\t' read -r used secure ssid label <<<"$r"
    lines+=("$label"); ssid_of["$label"]=$ssid; used_of["$label"]=$used; secure_of["$label"]=$secure
done

# Actions go first so they stay visible however many networks there are;
# the first network (the connected one, if any) starts highlighted.
choice=$( { printf '󰑐  Rescan\n󰖪  Turn Wi-Fi off\n󰒓  Network settings\n'; printf '%s\n' "${lines[@]}"; } |
          menu "󰖩 Wi-Fi" -selected-row $(( ${#lines[@]} > 0 ? 3 : 0 )) ) || exit 0

case "$choice" in
    *"Rescan")           nmcli dev wifi rescan 2>/dev/null; sleep 2; exec "$0" ;;
    *"Turn Wi-Fi off")   nmcli radio wifi off && notify-send -i network-wireless-offline "Wi-Fi" "Turned off"; exit 0 ;;
    *"Network settings") nm-connection-editor & exit 0 ;;
esac

ssid=${ssid_of["$choice"]}
[ -n "$ssid" ] || exit 0

if [ "${used_of["$choice"]}" = 1 ]; then
    nmcli connection down id "$ssid" >/dev/null 2>&1 && notify-send -i network-wireless-offline "Wi-Fi" "Disconnected from $ssid"
    exit 0
fi

# Saved network -> just bring it up
if nmcli -t -f NAME connection show | grep -Fxq -- "$ssid"; then
    if nmcli connection up id "$ssid" >/dev/null 2>&1; then
        notify-send -i network-wireless "Wi-Fi" "Connected to $ssid"; exit 0
    fi
fi

# New network -> ask for the password if it's secured
if [ "${secure_of["$choice"]}" = 1 ]; then
    pw=$(rofi -dmenu -password -p "Password for $ssid" -theme "$THEME" -theme-str 'listview { enabled: false; }' </dev/null) || exit 0
    [ -n "$pw" ] || exit 0
    out=$(nmcli device wifi connect "$ssid" password "$pw" 2>&1)
else
    out=$(nmcli device wifi connect "$ssid" 2>&1)
fi

if [ $? -eq 0 ]; then
    notify-send -i network-wireless "Wi-Fi" "Connected to $ssid"
else
    notify-send -u critical -i network-wireless-offline "Wi-Fi" "Couldn't connect to $ssid\n${out#Error: }"
fi
