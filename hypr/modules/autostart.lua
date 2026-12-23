-- Session autostart
--
-- Runs once when Hyprland starts (`hyprland.start`).
-- hyprpolkitagent is already managed by systemd user unit, so it is not launched here.

local function start_apps()
  local cmds = {
    -- Propagate Wayland environment to systemd & dbus
    "dbus-update-activation-environment --systemd WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE XDG_CURRENT_DESKTOP",
    "systemctl --user import-environment WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE XDG_CURRENT_DESKTOP",

    -- Core desktop daemons
    "awww-daemon",
    "swaync",
    "hypridle",
    "nm-applet",
    "blueman-applet",

    -- Waybar (reads standard ~/.config/waybar/config.jsonc & style.css)
    "waybar",

    -- Quickshell desktop overview (SUPER+A)
    'qs --log-rules "qt.qpa.wayland.textinput.warning=false" -c overview',

    -- Clipboard history watcher
    "wl-paste --type text --watch cliphist store",
    "wl-paste --type image --watch cliphist store",
  }

  for _, cmd in ipairs(cmds) do
    hl.exec_cmd(cmd)
  end
end

if hl and hl.on then
  hl.on("hyprland.start", start_apps)
end
