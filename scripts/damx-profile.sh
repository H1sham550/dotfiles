#!/usr/bin/env bash
# damx-profile.sh — Control Acer Nitro thermal profiles directly via /var/run/DAMX.sock
#
# Replaces Waybar's generic power-profiles-daemon module (which uses PlatformDriver: placeholder
# on Acer laptops and does not sync with DAMX / linuwu_sense).
#
# Usage:
#   damx-profile.sh status    Print JSON for Waybar
#   damx-profile.sh cycle     Cycle to the next thermal profile
#   damx-profile.sh menu      Pick a profile in rofi (or open DAMX GUI)

set -euo pipefail

mode="${1:-status}"

python3 - "$mode" <<'PY'
import json, os, socket, subprocess, sys

SOCK = "/var/run/DAMX.sock"
ICONS = {
    "low-power": "󰌪",
    "quiet": "󰒲",
    "balanced": "󰾅",
    "balanced-performance": "󰓅",
    "performance": "󰓅",
}
LABELS = {
    "low-power": "Eco (low-power)",
    "quiet": "Quiet",
    "balanced": "Balanced",
    "balanced-performance": "Performance",
    "performance": "Performance",
}

def damx_call(cmd, params=None):
    payload = {"command": cmd}
    if params is not None:
        payload["params"] = params
    s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
    s.settimeout(2.0)
    s.connect(SOCK)
    s.sendall((json.dumps(payload) + "\n").encode())
    raw = s.recv(4096).decode(errors="replace")
    s.close()
    return json.loads(raw)

def refresh_waybar():
    subprocess.run(["pkill", "-RTMIN+9", "waybar"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

def notify(msg, urgency="low"):
    subprocess.run(["notify-send", "-t", "2000", "-u", urgency, "DAMX Profile", msg], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

def set_profile(profile):
    res = damx_call("set_thermal_profile", {"profile": profile})
    if res.get("success"):
        refresh_waybar()
        notify(LABELS.get(profile, profile))
    else:
        notify(f"Failed: {res.get('error', 'unknown error')}", "critical")

mode = sys.argv[1]

try:
    info = damx_call("get_thermal_profile")
    if not info.get("success"):
        raise RuntimeError(info.get("error", "DAMX error"))
    current = info["data"]["current"]
    available = info["data"]["available"]
except Exception as e:
    if mode == "status":
        print(json.dumps({"text": "󰗑", "class": "error", "tooltip": f"DAMX unavailable: {e}"}))
        sys.exit(0)
    notify(f"DAMX unavailable: {e}", "critical")
    sys.exit(1)

if mode == "status":
    icon = ICONS.get(current, "󰗑")
    label = LABELS.get(current, current)
    print(json.dumps({
        "text": icon,
        "class": current,
        "tooltip": f"DAMX: {label}\nLeft-click: cycle · Right-click: menu · Middle-click: open DAMX",
    }))
elif mode == "cycle":
    idx = available.index(current) if current in available else -1
    nxt = available[(idx + 1) % len(available)]
    set_profile(nxt)
elif mode == "menu":
    lines = [f"{'✓' if p == current else ' '} {ICONS.get(p, '󰗑')}  {LABELS.get(p, p)}\t{p}" for p in available]
    lines.append("  󰒓  Open DAMX GUI\t__gui__")
    display = "\n".join(line.split("\t")[0] for line in lines)
    p = subprocess.run(
        ["rofi", "-dmenu", "-i", "-p", "Power Profile", "-theme-str", "window { width: 380px; } listview { lines: 6; }"],
        input=display, text=True, capture_output=True
    )
    chosen = p.stdout.strip()
    if not chosen:
        sys.exit(0)
    target = next((line.split("\t")[1] for line in lines if line.split("\t")[0] == chosen), None)
    if target == "__gui__":
        subprocess.Popen(["DAMX"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
    elif target:
        set_profile(target)
else:
    print("Usage: damx-profile.sh {status|cycle|menu}", file=sys.stderr)
    sys.exit(1)
PY
