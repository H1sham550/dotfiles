#!/usr/bin/env bash
# keybinds.sh — Dynamic, searchable keybind cheatsheet (SUPER + H)
#
# Reads `{ description = "..." }` entries directly from ~/dotfiles/hypr/modules/keybinds.lua
# so this list stays automatically in sync whenever you edit your binds! Zero extra dependencies.

set -euo pipefail

KEYBINDS_FILE="$HOME/dotfiles/hypr/modules/keybinds.lua"

list_binds() {
  python3 - "$KEYBINDS_FILE" <<'PY'
import re, sys

text = open(sys.argv[1]).read()
rows = []

for line in text.splitlines():
    m = re.match(r'^\s*bind\("([^"]+)",.*description\s*=\s*"([^"]+)"', line)
    if m:
        rows.append((m.group(1), m.group(2)))

# Compact summaries for loop-generated & mouse binds
rows.extend([
    ("SUPER + Arrows / hjkl", "Move focus"),
    ("SUPER + CTRL + Arrows", "Move window"),
    ("SUPER + 1..0", "Switch workspace (SHIFT move, CTRL silent)"),
    ("SUPER + U / SHIFT + U", "Toggle / move to scratchpad"),
    ("SUPER + Scroll / , .", "Prev / next workspace"),
    ("SUPER + Left Drag", "Drag window"),
    ("SUPER + Right Drag", "Resize window"),
    ("Volume / Brightness / Media", "Hardware keys (works on lock screen)"),
])

width = max((len(k) for k, _ in rows), default=24)
for chord, desc in rows:
    print(f"{chord:<{width}}   {desc}")
PY
}

list_binds | rofi -dmenu -i -p "Keybinds" -theme-str 'window { width: 680px; } listview { lines: 16; }' >/dev/null || true
