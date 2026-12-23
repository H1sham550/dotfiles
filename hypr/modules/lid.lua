-- Laptop lid / clamshell handler with live toggle support
--
-- State file: ~/.local/state/hypr/clamshell_enabled
--   "1" (default when file exists with 1) = stay awake with lid closed IF an external monitor is attached
--   "0" (or missing)                      = always suspend on lid close
--
-- Toggle anytime with SUPER+ALT+L (runs ~/dotfiles/scripts/toggle-clamshell.sh).

local home = os.getenv("HOME") or ""
local state_file = home .. "/.local/state/hypr/clamshell_enabled"

local function clamshell_enabled()
  local f = io.open(state_file, "r")
  if not f then
    return false
  end
  local content = (f:read("*l") or ""):gsub("%s+", "")
  f:close()
  return content == "1"
end

local function has_external_monitor()
  local p = io.popen("hyprctl monitors all -j 2>/dev/null")
  if not p then
    return false
  end
  local out = p:read("*a") or ""
  p:close()
  -- Look for any monitor name other than eDP-1
  for name in out:gmatch('"name"%s*:%s*"([^"]+)"') do
    if name ~= "eDP-1" then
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
    mode = "1920x1080@144",
    position = "0x0",
    scale = "1",
    disabled = false,
  })
end, { locked = true })
