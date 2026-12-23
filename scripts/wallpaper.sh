#!/usr/bin/env bash
# wallpaper.sh — Fast, single-pass wallpaper & wallust switcher
#
# Supports:
#   - Static images & GIFs via awww (smooth transition)
#   - Videos (.mp4/.mkv/.webm) via mpvpaper (auto-pauses on fullscreen)
#   - Single-pass wallust run
#
# Usage:
#   wallpaper.sh                 Open rofi picker
#   wallpaper.sh --random        Pick a random wallpaper
#   wallpaper.sh /path/to/file   Apply a specific wallpaper directly

set -euo pipefail

WALL_DIR="$HOME/Pictures/wallpapers"
WALLUST_DIR="$HOME/dotfiles/wallust"
WALLUST_CFG="$WALLUST_DIR/wallust.toml"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/hypr"
CURRENT_LINK="$STATE_DIR/current_wallpaper"
ROFI_CFG="$HOME/.config/rofi/config-wallpaper.rasi"

# Smooth, snappy awww transition
TRANSITION_ARGS=(
  --transition-type fade
  --transition-duration 0.4
  --transition-fps 60
)

mkdir -p "$STATE_DIR" "$HOME/.config/rofi/wallust" "$HOME/.config/swaync/wallust" "$HOME/.config/nwg-dock-hyprland/wallust"

is_video() {
  case "${1,,}" in
    *.mp4|*.mkv|*.webm|*.mov) return 0 ;;
    *) return 1 ;;
  esac
}

pick_with_rofi() {
  # Build newline-separated list with icon hints for images/GIFs
  local list=""
  while IFS= read -r -d '' file; do
    local name
    name="$(basename "$file")"
    if is_video "$file"; then
      list+="${name}\0icon\x1fvideo-x-generic\n"
    else
      list+="${name}\0icon\x1f${file}\n"
    fi
  done < <(find "$WALL_DIR" -maxdepth 2 -type f \( \
      -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' \
      -o -iname '*.webp' -o -iname '*.gif' \
      -o -iname '*.mp4' -o -iname '*.mkv' -o -iname '*.webm' \
    \) -print0 | sort -z)

  local chosen
  chosen="$(printf '%b' "$list" | rofi -dmenu -i -show-icons -p 'Wallpaper' -config "$ROFI_CFG")"
  [[ -n "$chosen" ]] || exit 0
  find "$WALL_DIR" -maxdepth 2 -type f -name "$chosen" -print -quit
}

pick_random() {
  find "$WALL_DIR" -maxdepth 2 -type f \( \
      -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' \
      -o -iname '*.webp' -o -iname '*.gif' \
    \) | shuf -n 1
}

apply_colors_and_reload() {
  local palette_source="$1"

  # Single wallust pass using unified config (uses dotfiles config & templates directly)
  wallust run -s -d "$WALLUST_DIR" -C "$WALLUST_CFG" "$palette_source" >/dev/null 2>&1 || true

  # Reload running apps in parallel — no sleep loops, no Refresh.sh double-reload
  (
    pgrep -x waybar >/dev/null && pkill -SIGUSR2 -x waybar || true
    pgrep -x cava   >/dev/null && pkill -USR2 -x cava     || true
    if pidof kitty >/dev/null 2>&1; then
      kill -SIGUSR1 $(pidof kitty) 2>/dev/null || true
    fi
    if command -v swaync-client >/dev/null 2>&1 && pgrep -x swaync >/dev/null; then
      swaync-client --reload-css >/dev/null 2>&1 || true
    fi
    # Update Hyprland border colors immediately without a full config reload
    hyprctl eval '
      local home = os.getenv("HOME") or ""
      local f = io.open(home .. "/.config/wallust/wallust-hyprland.conf", "r")
      if f then
        local c = {}
        for line in f:lines() do
          local n, h = line:match("^%s*%$([%w_]+)%s*=%s*rgb%(([0-9A-Fa-f]+)%)")
          if n and h then c[n:lower()] = "rgb(" .. h:upper() .. ")" end
        end
        f:close()
        if c.color12 and c.color10 then
          hl.config({ general = { col = { active_border = c.color12, inactive_border = c.color10 } } })
        end
      end
    ' >/dev/null 2>&1 || true
  ) &
}

# Resolve target wallpaper
case "${1:-}" in
  "")       WALL="$(pick_with_rofi)" ;;
  --random) WALL="$(pick_random)" ;;
  *)        WALL="$1" ;;
esac

[[ -f "$WALL" ]] || { echo "Wallpaper not found: $WALL" >&2; exit 1; }

if is_video "$WALL"; then
  # Stop any running mpvpaper, start new one (auto-pauses when fullscreen)
  pkill -x mpvpaper 2>/dev/null || true
  mpvpaper -f -p -a full -o "no-audio loop hwdec=auto" ALL "$WALL" >/dev/null 2>&1 &
  disown

  # Extract a frame for wallust color generation & hyprlock fallback
  frame="$STATE_DIR/video_frame.png"
  if command -v ffmpeg >/dev/null 2>&1; then
    ffmpeg -y -i "$WALL" -frames:v 1 -q:v 2 "$frame" >/dev/null 2>&1 || true
    ln -sf "$frame" "$CURRENT_LINK"
    apply_colors_and_reload "$frame"
  fi
else
  # Stop mpvpaper if switching back from a video wallpaper
  pkill -x mpvpaper 2>/dev/null || true
  # Ensure awww-daemon is running
  pgrep -x awww-daemon >/dev/null || { awww-daemon >/dev/null 2>&1 & disown; }
  awww img "$WALL" "${TRANSITION_ARGS[@]}"
  ln -sf "$WALL" "$CURRENT_LINK"
  apply_colors_and_reload "$WALL"
fi
