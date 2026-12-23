-- Per-monitor workspace pinning
--
-- External monitor (left): workspaces 1–5
-- Laptop screen (right):   workspaces 6–10
-- When the external monitor is unplugged, Hyprland automatically moves 1–5 onto eDP-1.

local external = "desc:LG Electronics 24GL600F 0x0003A66F"
local laptop   = "eDP-1"

for i = 1, 5 do
  hl.workspace_rule({
    workspace = tostring(i),
    monitor = external,
    default = (i == 1),
  })
end

for i = 6, 10 do
  hl.workspace_rule({
    workspace = tostring(i),
    monitor = laptop,
    default = (i == 6),
  })
end
