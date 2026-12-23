#!/usr/bin/env bash
# audio-switch.sh — Switch default audio output (and move active streams) via rofi (SUPER + ALT + A)

set -euo pipefail

default_sink="$(pactl get-default-sink 2>/dev/null || true)"

# Build list: "display_label<TAB>sink_name"
menu_data="$(python3 - "$default_sink" <<'PY'
import json, subprocess, sys

default_name = sys.argv[1]
sinks = json.loads(subprocess.check_output(["pactl", "-f", "json", "list", "sinks"], text=True))

for s in sinks:
    name = s.get("name", "")
    desc = s.get("description") or name
    prefix = "✓ " if name == default_name else "  "
    print(f"{prefix}{desc}\t{name}")
PY
)"

[[ -n "$menu_data" ]] || { notify-send "Audio" "No output devices found"; exit 1; }

chosen_label="$(printf '%s\n' "$menu_data" | cut -f1 | rofi -dmenu -i -p "Audio Output" -theme-str 'window { width: 520px; } listview { lines: 6; }')"
[[ -n "$chosen_label" ]] || exit 0

chosen_sink="$(printf '%s\n' "$menu_data" | awk -F'\t' -v lbl="$chosen_label" '$1 == lbl { print $2; exit }')"
[[ -n "$chosen_sink" ]] || exit 1

pactl set-default-sink "$chosen_sink"

# Move all currently playing audio streams to the new output immediately
while read -r input_id _; do
  [[ -n "$input_id" ]] && pactl move-sink-input "$input_id" "$chosen_sink" 2>/dev/null || true
done < <(pactl list short sink-inputs 2>/dev/null || true)

notify-send -t 2500 "Audio Output" "${chosen_label#✓ }"
