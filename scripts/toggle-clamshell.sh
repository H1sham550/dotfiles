#!/usr/bin/env bash
# toggle-clamshell.sh — Toggle what happens when closing the laptop lid
#
# ON  (1): Keep laptop awake with lid closed when an external monitor is connected
#          (still suspends if no external monitor is attached).
# OFF (0): Always suspend when closing the lid.

set -euo pipefail

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/hypr"
STATE_FILE="$STATE_DIR/clamshell_enabled"

mkdir -p "$STATE_DIR"

current="0"
if [[ -f "$STATE_FILE" ]]; then
  current="$(tr -d '[:space:]' < "$STATE_FILE")"
fi

if [[ "$current" == "1" ]]; then
  echo "0" > "$STATE_FILE"
  notify-send -t 3000 "Lid Behavior" "Closing lid will ALWAYS sleep"
else
  echo "1" > "$STATE_FILE"
  notify-send -t 3000 "Lid Behavior" "Clamshell ON: stay awake when external monitor is connected"
fi

# Refresh Waybar clamshell indicator immediately if running
pkill -RTMIN+8 waybar 2>/dev/null || true
