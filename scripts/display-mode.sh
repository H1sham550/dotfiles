#!/usr/bin/env bash
# display-mode.sh — Monitor switcher + nwg-displays launcher for Hyprland (Lua)
#
# Usage:
#   display-mode.sh dual       External (LEFT, 144Hz) + Laptop (RIGHT, 144Hz)
#   display-mode.sh single     Laptop only (144Hz)
#   display-mode.sh external   External only (144Hz)
#   display-mode.sh gui        Open nwg-displays (saves to ~/.local/state/hypr/monitors.conf)
#   display-mode.sh reset      Delete nwg-displays override and reload defaults
#   display-mode.sh menu       Pick an option with rofi

set -euo pipefail

LAPTOP="eDP-1"
EXTERNAL="desc:LG Electronics 24GL600F 0x0003A66F"
LAPTOP_MODE="1920x1080@144"
EXTERNAL_MODE="1920x1080@144"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/hypr"

apply_dual() {
  # Non-negative coords (external 0x0, laptop 1920x0) so nwg-displays shows both monitors!
  # Move laptop to 1920x0 FIRST, then place external at 0x0 — one atomic eval avoids overlap.
  hyprctl eval "
    hl.monitor({ output = '$LAPTOP', disabled = false, mode = '$LAPTOP_MODE', position = '1920x0', scale = '1' })
    hl.monitor({ output = '$EXTERNAL', disabled = false, mode = '$EXTERNAL_MODE', position = '0x0', scale = '1' })
  " >/dev/null
  notify-send -t 2500 "Display Mode" "Dual: External (left, 144Hz) + Laptop (right, 144Hz)"
}

apply_single() {
  # Disable external FIRST so 0x0 is free before placing laptop there
  hyprctl eval "
    hl.monitor({ output = '$EXTERNAL', disabled = true })
    hl.monitor({ output = '$LAPTOP', disabled = false, mode = '$LAPTOP_MODE', position = '0x0', scale = '1' })
  " >/dev/null
  notify-send -t 2500 "Display Mode" "Single: Laptop only (144Hz)"
}

apply_external() {
  # Disable laptop FIRST so 0x0 is free before placing external there
  hyprctl eval "
    hl.monitor({ output = '$LAPTOP', disabled = true })
    hl.monitor({ output = '$EXTERNAL', disabled = false, mode = '$EXTERNAL_MODE', position = '0x0', scale = '1' })
  " >/dev/null
  notify-send -t 2500 "Display Mode" "External only (144Hz)"
}

open_gui() {
  mkdir -p "$STATE_DIR"
  nwg-displays -m "$STATE_DIR/monitors.conf" -w "$STATE_DIR/workspaces.conf" &
  disown
}

reset_gui() {
  rm -f "$STATE_DIR/monitors.conf" "$STATE_DIR/workspaces.conf"
  hyprctl reload >/dev/null
  notify-send -t 2500 "Display Mode" "Reset to monitors.lua defaults"
}

choice="${1:-menu}"

if [[ "$choice" == "menu" ]]; then
  choice="$(printf 'dual\nsingle\nexternal\ngui\nreset\n' | rofi -dmenu -p 'Display Mode')"
fi

case "$choice" in
  dual)     apply_dual ;;
  single)   apply_single ;;
  external) apply_external ;;
  gui)      open_gui ;;
  reset)    reset_gui ;;
  "")       exit 0 ;;
  *)        echo "Usage: $0 {dual|single|external|gui|reset|menu}" >&2; exit 1 ;;
esac
