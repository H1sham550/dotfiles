-- Hyprland Lua entrypoint (Hyprland 0.57+)
--
-- Each module lives in ~/.config/hypr/modules/.
-- Edit any file, then press SUPER+SHIFT+R (or run `hyprctl reload`) to apply.

local config_home = os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")
local modules_dir = config_home .. "/hypr/modules"

local function load(name)
  local path = modules_dir .. "/" .. name .. ".lua"
  local ok, err = pcall(dofile, path)
  if not ok then
    print("[ERROR] Failed to load " .. path .. ": " .. tostring(err))
  end
end

load("env")
load("monitors")
load("workspaces")
load("settings")
load("decorations")
load("animations")
load("rules")
load("lid")
load("autostart")
load("keybinds")
