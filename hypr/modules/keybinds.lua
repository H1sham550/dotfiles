-- Keybindings
--
-- Edit the `apps` table below to swap default apps in one place.
-- Press SUPER+SHIFT+R after editing to reload Hyprland.

local home = os.getenv("HOME") or ""
local dsp = hl.dsp

-- Default applications (easy to change!)
local apps = {
  terminal    = "kitty",
  files       = "thunar",
  files_tui   = "kitty -e yazi",
  browser     = "xdg-open https://",
  launcher    = "rofi -show drun -modi drun,filebrowser,run,window",
  window_list = "rofi -show window",
  wallpaper   = home .. "/dotfiles/scripts/wallpaper.sh",
  wallpaper_random = home .. "/dotfiles/scripts/wallpaper.sh --random",
  clipboard   = "cliphist list | rofi -dmenu -config $HOME/.config/rofi/config-clipboard.rasi | cliphist decode | wl-copy",
  lock        = "pidof hyprlock || hyprlock",
  powermenu   = "wlogout",
  notify_cc   = "swaync-client -t -sw",
  overview    = "qs ipc -c overview call overview toggle",
  dock_toggle = "pkill -f '^nwg-dock-hyprland' || nwg-dock-hyprland -p bottom -x -i 32 -g kitty-dropterm -mb 7 -mt 7 -c 'rofi -show drun' &",
  display_mode = home .. "/dotfiles/scripts/display-mode.sh menu",
  clamshell    = home .. "/dotfiles/scripts/toggle-clamshell.sh",
  keybinds_ui  = home .. "/dotfiles/scripts/keybinds.sh",
  ocr          = home .. "/dotfiles/scripts/ocr.sh",
  audio_switch = home .. "/dotfiles/scripts/audio-switch.sh",
  emoji        = home .. "/dotfiles/scripts/emoji.sh",
}

local function exec(cmd)
  return dsp.exec_cmd(cmd)
end

local function bind(chord, action, opts)
  if opts then
    hl.bind(chord, action, opts)
  else
    hl.bind(chord, action)
  end
end

-- Core apps & menus
bind("SUPER + Return", exec(apps.terminal), { description = "Open terminal" })
bind("SUPER + SHIFT + Return", function()
  hl.exec_cmd('hyprctl clients -j | grep -q \'"class":[[:space:]]*"kitty-dropterm"\' || kitty --class kitty-dropterm')
  hl.dispatch(dsp.focus({ workspace = "special:dropterm" }))
end, { description = "Toggle dropdown terminal" })
bind("SUPER + D", exec(apps.launcher), { description = "App launcher" })
bind("SUPER + E", exec(apps.files), { description = "File manager" })
bind("SUPER + SHIFT + E", exec(apps.files_tui), { description = "Terminal file manager (yazi)" })
bind("SUPER + B", exec(apps.browser), { description = "Default browser" })
bind("SUPER + Tab", exec(apps.window_list), { description = "Window switcher" })
bind("SUPER + A", exec(apps.overview), { description = "Desktop overview" })
bind("CTRL + ALT + D", exec(apps.dock_toggle), { description = "Toggle dock" })
bind("SUPER + W", exec(apps.wallpaper), { description = "Select wallpaper" })
bind("SUPER + SHIFT + W", exec(apps.wallpaper_random), { description = "Random wallpaper" })
bind("SUPER + ALT + V", exec(apps.clipboard), { description = "Clipboard history" })
bind("SUPER + SHIFT + N", exec(apps.notify_cc), { description = "Notification panel" })
bind("CTRL + ALT + L", exec(apps.lock), { description = "Lock screen" })
bind("CTRL + ALT + P", exec(apps.powermenu), { description = "Power menu" })

-- Display & laptop controls
bind("SUPER + ALT + M", exec(apps.display_mode), { description = "Switch monitor layout" })
bind("SUPER + ALT + L", exec(apps.clamshell), { description = "Toggle lid clamshell mode" })
bind("SUPER + SHIFT + R", exec("hyprctl reload"), { description = "Reload Hyprland config" })
bind("SUPER + ALT + B", exec("pkill -x waybar || waybar"), { description = "Toggle Waybar" })
bind("SUPER + H", exec(apps.keybinds_ui), { description = "Keybind cheatsheet" })
bind("SUPER + ALT + A", exec(apps.audio_switch), { description = "Switch audio output" })
bind("SUPER + ALT + E", exec(apps.emoji), { description = "Emoji picker" })
bind("SUPER + SHIFT + O", exec(apps.ocr), { description = "OCR region to clipboard" })

-- Window management
bind("SUPER + Q", function() hl.dispatch(dsp.window.close()) end, { description = "Close active window" })
bind("SUPER + SHIFT + Q", function() hl.dispatch(dsp.window.kill()) end, { description = "Force-kill active window process" })
bind("SUPER + F", function() hl.dispatch(dsp.window.fullscreen({ mode = "maximized" })) end, { description = "Maximize window" })
bind("SUPER + SHIFT + F", function() hl.dispatch(dsp.window.fullscreen({ mode = "fullscreen" })) end, { description = "Fullscreen window" })
bind("SUPER + SPACE", function() hl.dispatch(dsp.window.float({ action = "toggle" })) end, { description = "Toggle floating" })
bind("SUPER + ALT + P", function() hl.dispatch(dsp.window.pin()) end, { description = "Pin floating window across workspaces" })
bind("SUPER + P", function() hl.dispatch(dsp.window.pseudo()) end, { description = "Toggle pseudo (dwindle)" })
bind("SUPER + SHIFT + I", function() hl.dispatch(dsp.layout("togglesplit")) end, { description = "Toggle split (dwindle)" })

-- Focus movement (arrow keys + vim keys)
local dirs = {
  { key = "left",  dir = "left"  },
  { key = "right", dir = "right" },
  { key = "up",    dir = "up"    },
  { key = "down",  dir = "down"  },
  { key = "h",     dir = "left"  },
  { key = "l",     dir = "right" },
  { key = "k",     dir = "up"    },
  { key = "j",     dir = "down"  },
}
for _, d in ipairs(dirs) do
  bind("SUPER + " .. d.key, function() hl.dispatch(dsp.focus({ direction = d.dir })) end)
end

-- Move windows (SUPER + CTRL + arrows)
for _, d in ipairs({ "left", "right", "up", "down" }) do
  bind("SUPER + CTRL + " .. d, function() hl.dispatch(dsp.window.move({ direction = d })) end)
end

-- Workspaces 1–10 (switch, move, move silently)
for i = 1, 10 do
  local key = (i == 10) and "0" or tostring(i)
  bind("SUPER + " .. key, function() hl.dispatch(dsp.focus({ workspace = i })) end)
  bind("SUPER + SHIFT + " .. key, function() hl.dispatch(dsp.window.move({ workspace = i })) end)
  bind("SUPER + CTRL + " .. key, function() hl.dispatch(dsp.window.move({ workspace = i, follow = false })) end)
end

-- Special workspace (scratchpad)
bind("SUPER + U", function() hl.dispatch(dsp.focus({ workspace = "special" })) end)
bind("SUPER + SHIFT + U", function() hl.dispatch(dsp.window.move({ workspace = "special" })) end)

-- Scroll through workspaces
bind("SUPER + mouse_down", function() hl.dispatch(dsp.focus({ workspace = "e+1" })) end)
bind("SUPER + mouse_up", function() hl.dispatch(dsp.focus({ workspace = "e-1" })) end)
bind("SUPER + period", function() hl.dispatch(dsp.focus({ workspace = "e+1" })) end)
bind("SUPER + comma", function() hl.dispatch(dsp.focus({ workspace = "e-1" })) end)

-- Mouse drag move / resize
bind("SUPER + mouse:272", dsp.window.drag(), { mouse = true })
bind("SUPER + mouse:273", dsp.window.resize(), { mouse = true })

-- Screen zoom (SUPER + ALT + scroll, SUPER + ALT + 0 to reset)
local function adjust_zoom(delta)
  local current = tonumber(hl.get_config("cursor.zoom_factor")) or 1.0
  local target = current + delta
  if target < 1.0 then target = 1.0 elseif target > 4.0 then target = 4.0 end
  hl.config({ cursor = { zoom_factor = target } })
end
bind("SUPER + ALT + mouse_up", function() adjust_zoom(0.25) end, { description = "Zoom in" })
bind("SUPER + ALT + mouse_down", function() adjust_zoom(-0.25) end, { description = "Zoom out" })
bind("SUPER + ALT + 0", function() hl.config({ cursor = { zoom_factor = 1.0 } }) end, { description = "Reset zoom" })

-- Screenshots (region -> swappy editor, or direct clipboard)
bind("Print", exec('grim -g "$(slurp)" - | swappy -f -'), { description = "Screenshot region (annotate)" })
bind("SHIFT + Print", exec('grim -g "$(slurp)" - | wl-copy && notify-send "Screenshot" "Copied region to clipboard"'), { description = "Screenshot region (clipboard)" })
bind("SUPER + Print", exec('grim - | wl-copy && notify-send "Screenshot" "Copied screen to clipboard"'), { description = "Screenshot full screen" })

-- Audio, media & brightness (locked = works even on lock screen)
local osd = home .. "/dotfiles/scripts/osd.sh "
bind("XF86AudioRaiseVolume", exec(osd .. "vol-up"), { locked = true, repeating = true })
bind("XF86AudioLowerVolume", exec(osd .. "vol-down"), { locked = true, repeating = true })
bind("XF86AudioMute", exec(osd .. "vol-mute"), { locked = true })
bind("XF86AudioMicMute", exec(osd .. "mic-mute"), { locked = true })
bind("XF86AudioPlay", exec("playerctl play-pause"), { locked = true })
bind("XF86AudioPause", exec("playerctl play-pause"), { locked = true })
bind("XF86AudioNext", exec("playerctl next"), { locked = true })
bind("XF86AudioPrev", exec("playerctl previous"), { locked = true })
bind("XF86MonBrightnessUp", exec(osd .. "bri-up"), { locked = true, repeating = true })
bind("XF86MonBrightnessDown", exec(osd .. "bri-down"), { locked = true, repeating = true })
