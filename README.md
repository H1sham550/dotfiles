# dotfiles

My independent Arch Linux + Hyprland (Lua) desktop configuration.

## Layout

```text
dotfiles/
├── hypr/                 # Hyprland Lua config, hypridle, hyprlock
│   ├── hyprland.lua      # Entrypoint loading modules/
│   ├── hypridle.conf     # Warn 9m, lock 10m, DPMS off 12m (no auto-suspend)
│   ├── hyprlock.conf     # Lock screen (uses current_wallpaper symlink + wallust)
│   └── modules/          # env, monitors, settings, decorations, animations, rules, lid, autostart, keybinds
├── waybar/               # Self-contained status bar (wallust colors + clamshell pill)
├── rofi/                 # Lean app launcher, clipboard & wallpaper picker configs
├── swaync/               # Notification daemon & control center (dedicated wallust CSS)
├── kitty/                # Terminal config (JetBrainsMono Nerd Font Mono, no remote control)
├── wallust/              # Single-pass dynamic color generator config & templates
├── wlogout/              # Power menu layout, style & icons
├── quickshell/           # Desktop overview (SUPER + A)
├── nwg-dock-hyprland/    # On-demand dock style (CTRL + ALT + D)
├── yazi/                 # Terminal file manager config & plugins
├── Thunar/uca.xml        # Thunar custom right-click actions
├── scripts/
│   ├── audio-switch.sh       # Switch audio output + move active streams (SUPER + ALT + A)
│   ├── damx-profile.sh       # Real Acer thermal profiles via /var/run/DAMX.sock (Waybar)
│   ├── display-mode.sh       # dual / single / external / nwg-displays GUI / reset
│   ├── emoji.sh              # Offline searchable emoji picker (SUPER + ALT + E)
│   ├── keybinds.sh           # Dynamic searchable keybind cheatsheet (SUPER + H)
│   ├── ocr.sh                # Region OCR to clipboard via tesseract (SUPER + SHIFT + O)
│   ├── osd.sh                # Volume & brightness progress OSD notifications
│   ├── toggle-clamshell.sh   # Toggle lid close behavior (stay awake docked vs always sleep)
│   ├── wallpaper.sh          # Fast single-pass awww (img/GIF) + mpvpaper (video) + wallust switcher
│   └── wifi-menu.sh          # Toggle Wi-Fi, scan & connect via nmcli + rofi (Waybar)
└── link.sh               # Symlink manager (with --dry-run & automatic backups)
```

## Core Keybindings

| Binding | Action |
|---|---|
| `SUPER + Return` | Open terminal (`kitty`) |
| `SUPER + SHIFT + Return` | Toggle dropdown terminal (`special:dropterm`) |
| `SUPER + D` | App launcher (`rofi`) |
| `SUPER + Tab` | Window switcher (`rofi`) |
| `SUPER + A` | Desktop overview (`quickshell`) |
| `CTRL + ALT + D` | Toggle dock (`nwg-dock-hyprland`) |
| `SUPER + E` | File manager (`thunar`) |
| `SUPER + SHIFT + E` | Terminal file manager (`yazi`) |
| `SUPER + B` | Default browser |
| `SUPER + W` / `SUPER + SHIFT + W` | Select / random wallpaper (`wallust` updates all apps) |
| `SUPER + ALT + V` | Clipboard history (`cliphist` + `rofi`) |
| `SUPER + SHIFT + N` | Notification panel (`swaync`) |
| `SUPER + ALT + M` | Monitor mode switcher (`dual` / `single` / `external`) |
| `SUPER + ALT + L` | Toggle laptop lid clamshell mode |
| `SUPER + ALT + B` | Toggle Waybar |
| `SUPER + SHIFT + R` | Reload Hyprland config |
| `SUPER + Q` / `SUPER + SHIFT + Q` | Close window / force-kill process |
| `SUPER + H` | Searchable keybind cheatsheet |
| `SUPER + F` / `SUPER + SHIFT + F` | Maximize / fullscreen |
| `SUPER + SPACE` | Toggle floating (stops tiling) |
| `SUPER + ALT + P` | Pin floating window across all workspaces |
| `SUPER + ALT + A` | Switch audio output device |
| `SUPER + ALT + E` | Emoji picker |
| `SUPER + SHIFT + O` | OCR screen region to clipboard |
| `SUPER + ALT + Scroll` / `0` | Zoom in/out / reset zoom |
| `SUPER + 1..0` | Workspaces (`1–5` external left, `6–10` laptop right) |
| `SUPER + U` / `SUPER + SHIFT + U` | Scratchpad workspace |
| `Print` / `SHIFT + Print` / `SUPER + Print` | Screenshot region (swappy) / region (clipboard) / full |
| `CTRL + ALT + L` / `CTRL + ALT + P` | Lock screen (`hyprlock`) / power menu (`wlogout`) |

## Key Packages

```text
hyprland hyprlock hypridle hyprpolkitagent uwsm xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
waybar rofi swaync kitty awww mpvpaper wallust wlogout quickshell nwg-dock-hyprland
thunar thunar-archive-plugin thunar-volman tumbler gvfs gvfs-mtp ffmpegthumbnailer yazi
grim slurp swappy hyprpicker cliphist wl-clipboard
pipewire wireplumber pipewire-pulse pamixer pavucontrol playerctl brightnessctl ddcutil
networkmanager network-manager-applet nm-connection-editor bluez blueman power-profiles-daemon
obs-studio dkms linux-headers ttf-jetbrains-mono-nerd
```

AUR (Acer Nitro ANV15-41): `linuwu-sense-dkms-git` (rebuilds automatically on every kernel update).

## Restore on a Fresh Install

```bash
git clone <your-repo-url> ~/dotfiles
cd ~/dotfiles
./link.sh --dry-run
./link.sh
./scripts/wallpaper.sh --random
```

Also enable user & system services as needed:
```bash
systemctl --user enable --now hyprpolkitagent.service pipewire.service wireplumber.service
sudo systemctl enable --now NetworkManager bluetooth power-profiles-daemon sddm
```

## Notes

- **Hybrid GPU (AMD + NVIDIA RTX 3050):** NVIDIA env vars live in `hypr/modules/env.lua`, and `cursor.no_hardware_cursors = 1` lives in `hypr/modules/settings.lua`.
- **System updates:** Standard `pacman` / `yay` only (no external dotfiles updater).
- **Backup before cutover:** `~/.dotfiles-backups/20261223-201333/` (safe to delete after a clean reboot test).
