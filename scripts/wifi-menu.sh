#!/usr/bin/env bash
# wifi-menu.sh — Toggle Wi-Fi, scan, and connect to networks via nmcli + rofi
# Left-click Waybar network icon -> this menu
# Right-click Waybar network icon -> nm-connection-editor (advanced/VPN/static IP)

set -euo pipefail

ROFI_CMD=(rofi -dmenu -i -p "Wi-Fi" -theme-str 'window { width: 460px; } listview { lines: 10; }')

wifi_state="$(nmcli radio wifi)"

if [[ "$wifi_state" == "disabled" ]]; then
  choice="$(printf '󰖩  Enable Wi-Fi\n󰒓  Open Connection Editor\n' | "${ROFI_CMD[@]}")"
  case "$choice" in
    *"Enable Wi-Fi"*)
      nmcli radio wifi on
      notify-send -t 2500 "Wi-Fi" "Turned ON — click again to pick a network"
      ;;
    *"Open Connection Editor"*)
      nm-connection-editor &
      disown
      ;;
  esac
  exit 0
fi

# Optionally trigger a fresh scan when invoked with --rescan
if [[ "${1:-}" == "--rescan" ]]; then
  notify-send -t 2000 "Wi-Fi" "Scanning for networks..."
  nmcli dev wifi rescan 2>/dev/null || true
  sleep 1.5
fi

# Build deduplicated list of visible networks (strongest signal first)
networks="$(nmcli -t -f IN-USE,SIGNAL,SECURITY,SSID dev wifi list --rescan auto 2>/dev/null | python3 - <<'PY'
import sys

seen = set()
rows = []
for raw in sys.stdin:
    line = raw.rstrip("\n")
    if not line:
        continue
    parts = line.split(":", 3)
    if len(parts) < 4:
        continue
    in_use, signal, sec, ssid = parts
    ssid = ssid.strip()
    if not ssid or ssid in seen:
        continue
    seen.add(ssid)
    try:
        sig = int(signal)
    except ValueError:
        sig = 0
    mark = "✓" if in_use == "*" else " "
    lock = "󰌾" if sec and sec != "--" else " "
    rows.append((sig, in_use == "*", f"{mark} {lock} {sig:>3}%  {ssid}\t{ssid}\t{sec}"))

rows.sort(key=lambda r: (r[1], r[0]), reverse=True)
for _, _, text in rows:
    print(text)
PY
)"

menu_lines="󰖪  Disable Wi-Fi
󰑐  Rescan Networks
󰒓  Open Connection Editor"
if [[ -n "$networks" ]]; then
  menu_lines="${menu_lines}"$'\n'"$(printf '%s\n' "$networks" | cut -f1)"
fi

chosen="$(printf '%s\n' "$menu_lines" | "${ROFI_CMD[@]}")"
[[ -n "$chosen" ]] || exit 0

case "$chosen" in
  *"Disable Wi-Fi"*)
    nmcli radio wifi off
    notify-send -t 2500 "Wi-Fi" "Turned OFF"
    ;;
  *"Rescan Networks"*)
    exec "$0" --rescan
    ;;
  *"Open Connection Editor"*)
    nm-connection-editor &
    disown
    ;;
  *)
    ssid="$(printf '%s\n' "$networks" | awk -F'\t' -v lbl="$chosen" '$1 == lbl { print $2; exit }')"
    sec="$(printf '%s\n' "$networks" | awk -F'\t' -v lbl="$chosen" '$1 == lbl { print $3; exit }')"
    [[ -n "$ssid" ]] || exit 0

    # If already saved, connect directly; otherwise prompt for password when secured
    if nmcli -t -f NAME connection show | grep -Fxq "$ssid"; then
      if nmcli connection up "$ssid" >/dev/null 2>&1; then
        notify-send -t 2500 "Wi-Fi" "Connected to $ssid"
      else
        notify-send -t 3000 -u critical "Wi-Fi" "Failed to connect to $ssid"
      fi
    elif [[ -n "$sec" && "$sec" != "--" ]]; then
      pass="$(rofi -dmenu -password -p "Password for $ssid" -theme-str 'window { width: 420px; } listview { lines: 0; }')"
      [[ -n "$pass" ]] || exit 0
      if nmcli dev wifi connect "$ssid" password "$pass" >/dev/null 2>&1; then
        notify-send -t 2500 "Wi-Fi" "Connected to $ssid"
      else
        notify-send -t 3000 -u critical "Wi-Fi" "Failed to connect to $ssid (check password)"
      fi
    else
      if nmcli dev wifi connect "$ssid" >/dev/null 2>&1; then
        notify-send -t 2500 "Wi-Fi" "Connected to $ssid"
      else
        notify-send -t 3000 -u critical "Wi-Fi" "Failed to connect to $ssid"
      fi
    fi
    ;;
esac
