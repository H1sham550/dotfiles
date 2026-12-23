-- Monitor layout
--
-- Single source of truth for displays (replaces nwg-displays + MonitorWatcher).
-- Dual layout: LG 24GL600F on the LEFT @ 144Hz, laptop (eDP-1) on the RIGHT @ 144Hz.
-- Single layout: When the external monitor is unplugged, eDP-1 runs alone at 0x0.
--
-- Use SUPER+ALT+M (scripts/display-mode.sh) to switch between:
--   dual     — external left + laptop right (both 144Hz)
--   single   — laptop only (144Hz)
--   external — external only (144Hz)

-- Wildcard fallback for any unknown display (e.g. projector/TV)
hl.monitor({
  output = "",
  mode = "preferred",
  position = "auto",
  scale = "1",
})

-- Laptop internal panel (anchored at 0x0)
hl.monitor({
  output = "eDP-1",
  mode = "1920x1080@144",
  position = "0x0",
  scale = "1",
})

-- External monitor: matched by description so it works across ports
-- auto-left places it directly to the LEFT of eDP-1 when plugged in.
hl.monitor({
  output = "desc:LG Electronics 24GL600F 0x0003A66F",
  mode = "1920x1080@144",
  position = "auto-left",
  scale = "1",
})
