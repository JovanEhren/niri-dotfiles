# niri dotfiles

My [niri](https://github.com/YaLTeR/niri) setup on Arch Linux: a flat waybar, rofi menus, a hyprlock lock screen and the Minecraft font everywhere. All the colors come from the current wallpaper.

![Desktop](screenshots/desktop.png)

| Launcher | Calendar (click the clock) | Lock screen |
|---|---|---|
| ![Launcher](screenshots/launcher.png) | ![Calendar](screenshots/calendar.png) | ![Lock screen](screenshots/lockscreen.png) |

## What's in it

| Part | Tool | Files |
|---|---|---|
| Compositor | niri | `.config/niri/config.kdl` |
| Bar | waybar | `.config/niri/waybar/` |
| Launcher, clipboard, wallpaper picker, Wi-Fi menu, calendar | rofi | `.config/niri/rofi/`, `.config/niri/scripts/` |
| Lock screen | hyprlock | `.config/niri/hyprlock.conf` |
| Idle (lock after 5 min, suspend after 30 min) | hypridle | `.config/niri/hypridle.conf` |
| Notifications | swaync | `.config/swaync/` |
| Power menu | wlogout | `.config/wlogout/`, `.config/niri/wlogout-layout` |
| Wallpaper | swaybg | `.config/niri/scripts/wallpaper.sh` |
| Colors from the wallpaper | matugen | `.config/matugen/` |
| System info | fastfetch | `.config/fastfetch/` |

Everything niri-specific lives in `~/.config/niri/`, so it won't clash with other desktops.

## Colors follow the wallpaper

Changing the wallpaper (Super+Shift+W) runs [matugen](https://github.com/InioX/matugen) on the image. matugen fills in the templates in `.config/matugen/templates/` and rewrites the color files for the bar, rofi, the lock screen, swaync, wlogout and niri's window borders. Black-and-white wallpapers get a monochrome scheme, everything else a vibrant one.

## Install (Arch)

**1. Packages**

```sh
sudo pacman -S niri waybar rofi swaync swaybg hyprlock hypridle matugen cliphist wl-clipboard \
  playerctl brightnessctl pavucontrol networkmanager nm-connection-editor libnotify ffmpeg libvips \
  polkit-gnome python fastfetch xdg-desktop-portal-gnome kitty
yay -S wlogout
```

**2. Font**

The bar, menus and lock screen use **Monocraft Nerd Font** (the Minecraft font). Download [minecraft_font.ttc](https://github.com/Mon4sm/monasm-dots/raw/main/font/minecraft_font.ttc), then install it:

```sh
mkdir -p ~/.local/share/fonts/Monocraft
cp minecraft_font.ttc ~/.local/share/fonts/Monocraft/
fc-cache -f
```

**3. Configs**

Back up your own `~/.config/niri`, `rofi`, `swaync`, `wlogout`, `matugen` and `fastfetch` first, then:

```sh
git clone https://github.com/JovanEhren/niri-dotfiles.git
cp -r niri-dotfiles/.config/* ~/.config/
```

**4. Wallpapers**

Put your wallpapers (jpg/png/webp) in `~/wallpapers`. None are included in this repo. Generate the first color scheme with:

```sh
~/.config/niri/scripts/wallpaper.sh set ~/wallpapers/<your-wallpaper>.png
```

For the fastfetch logo, put an image in `~/.config/fastfetch/images/` and set its name in `~/.config/fastfetch/launch.sh`.

**5. Log in to niri.** `shell.sh start` launches the wallpaper, bar, notifications, idle, polkit agent and clipboard history automatically.

## Keybinds

`Super` is the main key. Press **Super+Shift+/** in niri to see the full list.

| Key | Action |
|---|---|
| Super+Space | App launcher |
| Super+T / Super+Enter | Terminal (kitty) |
| Super+W | Firefox |
| Super+E | File manager |
| Super+Q | Close window |
| Super+F / Super+Alt+F | Maximize / fullscreen |
| Super+1…4 | Go to workspace |
| Super+Alt+1…4 | Move window to workspace |
| Super+L | Lock |
| Super+V | Clipboard history |
| Super+Shift+W | Wallpaper picker |
| Super+Ctrl+W | Random wallpaper |
| Super+N | Notification center |
| Ctrl+Alt+Delete | Power menu |
| Print | Screenshot (whole screen) |
| Super+Shift+S | Screenshot (select area) |
| Alt+Print | Screenshot (window) |
| Super+Shift+C | Color picker |
| Super+Ctrl+Alt+R | Restart bar + notifications |

## Bar

- **Workspaces:** 1–4. The active one is a pill, empty ones are dimmed.
- **Clock:** click for a calendar, hover for a small one.
- **Wi-Fi icon:** click to pick a network (asks for a password if needed), right-click for network settings.
- **Volume:** click for pavucontrol.
- **Brightness:** scroll to adjust.
- **Arch logo:** notification center. Right-click for Do Not Disturb.

## Notes

- The Wi-Fi interface (`wlp0s20f3`) is hard-coded in `.config/niri/waybar/config.jsonc`. Change it to yours (`ip link`).
- The monitor is `eDP-1` in a few places. Check yours with `niri msg outputs`.
- The keyboard-layout label on the bar is fixed text ("UK"). Edit `niri/language` in the waybar config.
- `scripts/power-default.sh` sets the power profile to power-saver at login. Remove its line from `config.kdl` if you don't want that.

## Credits

- Bar, lock screen and rofi wallpaper-picker design based on [J9133/hyprland-dotfile](https://github.com/J9133/hyprland-dotfile)
- Launcher theme by [adi1090x](https://github.com/adi1090x/rofi)
- Font: [Monocraft](https://github.com/IdreesInc/Monocraft)
