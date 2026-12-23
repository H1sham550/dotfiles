# dotfiles

My independent Arch Linux + Hyprland (Lua) desktop configuration, built incrementally from my starting KoolDots/JaKooLit setup.

## Planned Layout

```text
dotfiles/
├── hypr/       # Hyprland Lua config, hypridle, hyprlock
├── waybar/     # Status bar config & styles
├── rofi/       # App launcher & menus
├── swaync/     # Notification daemon
├── kitty/      # Terminal emulator
├── wallust/    # Dynamic wallpaper color templates
├── scripts/    # Custom desktop automation scripts
├── link.sh     # Plain bash symlink manager (with --dry-run & backups)
└── README.md
```

## Design Choices

- **Compositor config:** Hyprland Lua (`hyprland.lua`)
- **Dynamic theming:** `wallust` (single-pass, fast custom script)
- **Linking:** `link.sh` (zero extra dependencies, safe backups before replacing)
- **System updates:** Standard `pacman` / `yay` (independent of upstream dotfiles updaters)

## Linking

```bash
./link.sh --dry-run   # preview changes
./link.sh             # apply symlinks
```
