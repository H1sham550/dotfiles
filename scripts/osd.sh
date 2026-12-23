#!/usr/bin/env bash
# osd.sh — Volume & brightness controls with clean in-place progress notifications
#
# Uses swaync/libnotify synchronous hints so repeated key presses replace
# the same popup instead of stacking notifications. Zero extra daemons!

set -euo pipefail

STEP=5

notify_bar() {
  local tag="$1" title="$2" value="$3"
  notify-send \
    -t 1500 \
    -u low \
    -h "string:x-canonical-private-synchronous:${tag}" \
    -h "int:value:${value}" \
    "$title" "${value}%"
}

notify_text() {
  local tag="$1" title="$2" body="$3"
  notify-send \
    -t 1500 \
    -u low \
    -h "string:x-canonical-private-synchronous:${tag}" \
    "$title" "$body"
}

case "${1:-}" in
  vol-up)
    pamixer -u 2>/dev/null || true
    pamixer -i "$STEP"
    notify_bar "osd-volume" "󰕾 Volume" "$(pamixer --get-volume)"
    ;;
  vol-down)
    pamixer -u 2>/dev/null || true
    pamixer -d "$STEP"
    notify_bar "osd-volume" "󰖀 Volume" "$(pamixer --get-volume)"
    ;;
  vol-mute)
    pamixer -t
    if [[ "$(pamixer --get-mute)" == "true" ]]; then
      notify_text "osd-volume" "󰖁 Volume" "Muted"
    else
      notify_bar "osd-volume" "󰕾 Volume" "$(pamixer --get-volume)"
    fi
    ;;
  mic-mute)
    pamixer --default-source -t
    if [[ "$(pamixer --default-source --get-mute)" == "true" ]]; then
      notify_text "osd-mic" "󰍭 Microphone" "Muted"
    else
      notify_text "osd-mic" "󰍬 Microphone" "Unmuted"
    fi
    ;;
  bri-up)
    brightnessctl -q s "${STEP}%+"
    notify_bar "osd-brightness" "󰃠 Brightness" "$(brightnessctl -m | cut -d, -f4 | tr -d '%')"
    ;;
  bri-down)
    brightnessctl -q s "${STEP}%-"
    notify_bar "osd-brightness" "󰃟 Brightness" "$(brightnessctl -m | cut -d, -f4 | tr -d '%')"
    ;;
  *)
    echo "Usage: $0 {vol-up|vol-down|vol-mute|mic-mute|bri-up|bri-down}" >&2
    exit 1
    ;;
esac
