#!/usr/bin/env bash
# display-mode.sh — Simple, reliable monitor switcher for Hyprland (Lua API)
#
# Usage:
#   display-mode.sh dual       External (LEFT, 144Hz) + Laptop (RIGHT, 144Hz)
#   display-mode.sh single     Laptop only (144Hz)
#   display-mode.sh external   External only (144Hz)
#   display-mode.sh menu       Pick a layout with rofi

set -euo pipefail

LAPTOP="eDP-1"
EXTERNAL="desc:LG Electronics 24GL600F 0x0003A66F"
LAPTOP_MODE="1920x1080@144"
EXTERNAL_MODE="1920x1080@144"

apply_dual() {
  hyprctl eval "hl.monitor({ output = '$LAPTOP', disabled = false, mode = '$LAPTOP_MODE', position = '0x0', scale = '1' })" >/dev/null
  hyprctl eval "hl.monitor({ output = '$EXTERNAL', disabled = false, mode = '$EXTERNAL_MODE', position = 'auto-left', scale = '1' })" >/dev/null
  notify-send -t 2500 "Display Mode" "Dual: External (left, 144Hz) + Laptop (right, 144Hz)"
}

apply_single() {
  hyprctl eval "hl.monitor({ output = '$LAPTOP', disabled = false, mode = '$LAPTOP_MODE', position = '0x0', scale = '1' })" >/dev/null
  hyprctl eval "hl.monitor({ output = '$EXTERNAL', disabled = true })" >/dev/null
  notify-send -t 2500 "Display Mode" "Single: Laptop only (144Hz)"
}

apply_external() {
  hyprctl eval "hl.monitor({ output = '$EXTERNAL', disabled = false, mode = '$EXTERNAL_MODE', position = '0x0', scale = '1' })" >/dev/null
  hyprctl eval "hl.monitor({ output = '$LAPTOP', disabled = true })" >/dev/null
  notify-send -t 2500 "Display Mode" "External only (144Hz)"
}

choice="${1:-menu}"

if [[ "$choice" == "menu" ]]; then
  choice="$(printf 'dual\nsingle\nexternal\n' | rofi -dmenu -p 'Display Mode')"
fi

case "$choice" in
  dual)     apply_dual ;;
  single)   apply_single ;;
  external) apply_external ;;
  "")       exit 0 ;;
  *)        echo "Usage: $0 {dual|single|external|menu}" >&2; exit 1 ;;
esac
