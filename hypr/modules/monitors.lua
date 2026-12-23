-- Monitor layout
--
-- Defaults:
--   Dual layout:   LG 24GL600F on the LEFT @ 144Hz, laptop (eDP-1) on the RIGHT @ 144Hz.
--   Single layout: When the external monitor is unplugged, eDP-1 runs alone at 0x0.
--
-- GUI overrides (nwg-displays via SUPER+ALT+M -> gui):
--   nwg-displays saves to ~/.local/state/hypr/monitors.conf (keeping ~/dotfiles/ clean!).
--   If that file exists, its rules override the defaults below.
--   Run `~/dotfiles/scripts/display-mode.sh reset` to clear GUI overrides and return here.

local home = os.getenv("HOME") or ""
local gui_monitors = (os.getenv("XDG_STATE_HOME") or (home .. "/.local/state")) .. "/hypr/monitors.conf"

-- Wildcard fallback for any unknown display (e.g. projector/TV)
hl.monitor({
  output = "",
  mode = "preferred",
  position = "auto",
  scale = "1",
})

-- Default: external monitor on the LEFT at 0x0 (non-negative coords keep nwg-displays happy!)
hl.monitor({
  output = "desc:LG Electronics 24GL600F 0x0003A66F",
  mode = "1920x1080@144",
  position = "0x0",
  scale = "1",
})

-- Default: laptop internal panel to the RIGHT of external (auto-centers at 0x0 when unplugged)
hl.monitor({
  output = "eDP-1",
  mode = "1920x1080@144",
  position = "auto-right",
  scale = "1",
})

-- Load optional nwg-displays overrides (format: monitor=NAME,MODE,POS,SCALE[,transform,T])
local function load_nwg_monitors(path)
  local f = io.open(path, "r")
  if not f then
    return
  end

  for line in f:lines() do
    local spec = line:match("^%s*monitor%s*=%s*(.-)%s*$")
    if spec and spec ~= "" and not line:match("^%s*#") then
      local parts = {}
      for part in (spec .. ","):gmatch("([^,]*),") do
        parts[#parts + 1] = part:match("^%s*(.-)%s*$")
      end

      local name = parts[1] or ""
      local mode = parts[2] or ""
      if mode == "disable" or mode == "disabled" then
        hl.monitor({ output = name, disabled = true })
      elseif mode ~= "" then
        local rule = {
          output = name,
          mode = mode,
          position = (parts[3] and parts[3] ~= "") and parts[3] or "auto",
          scale = (parts[4] and parts[4] ~= "") and parts[4] or "1",
        }
        -- Optional extra fields (e.g. transform,1)
        if parts[5] == "transform" and parts[6] and tonumber(parts[6]) then
          rule.transform = tonumber(parts[6])
        end
        hl.monitor(rule)
      end
    end
  end

  f:close()
end

load_nwg_monitors(gui_monitors)
