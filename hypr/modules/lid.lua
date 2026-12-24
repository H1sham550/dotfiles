-- Laptop lid / clamshell handler with live toggle support
--
-- State file: ~/.local/state/hypr/clamshell_enabled
--   "1" = stay awake with lid closed IF an external monitor is connected
--   "0" (or missing) = always suspend on lid close
--
-- Toggle anytime with SUPER+ALT+L or the Waybar clamshell pill.

local home = os.getenv("HOME") or ""
local state_file = (os.getenv("XDG_STATE_HOME") or (home .. "/.local/state")) .. "/hypr/clamshell_enabled"

local function clamshell_enabled()
  local f = io.open(state_file, "r")
  if not f then
    return false
  end
  local content = (f:read("*l") or ""):gsub("%s+", "")
  f:close()
  return content == "1"
end

-- Uses native in-process hl.get_monitors() (never call `hyprctl` inside a Hyprland
-- Lua handler — that deadlocks Hyprland's IPC socket for 5s and returns empty!).
local function has_external_monitor()
  local ok, mons = pcall(hl.get_monitors)
  if not ok or type(mons) ~= "table" then
    return false
  end
  for _, m in ipairs(mons) do
    if m.name and m.name ~= "eDP-1" then
      return true
    end
  end
  return false
end

hl.bind("switch:on:Lid Switch", function()
  if clamshell_enabled() and has_external_monitor() then
    hl.monitor({ output = "eDP-1", disabled = true })
  else
    hl.exec_cmd("systemctl suspend")
  end
end, { locked = true })

hl.bind("switch:off:Lid Switch", function()
  hl.monitor({
    output = "eDP-1",
    disabled = false,
    mode = "1920x1080@144",
    position = "auto-right",
    scale = "1",
  })
end, { locked = true })
