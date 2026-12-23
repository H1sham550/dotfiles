-- Window and layer rules (kept minimal — only apps you actually use)

local function wrule(rule)
  if hl.window_rule then
    hl.window_rule(rule)
  end
end

local function lrule(rule)
  if hl.layer_rule then
    hl.layer_rule(rule)
  end
end

-- Dropdown terminal (replaces KoolDots' 27 KB Dropterminal.sh)
wrule({
  name = "dropdown-terminal",
  match = { class = "^(kitty-dropterm)$" },
  float = true,
  size = "(monitor_w*0.75) (monitor_h*0.55)",
  move = "12.5% 4%",
  workspace = "special:dropterm silent",
})

-- Floating utility windows
wrule({
  name = "float-pavucontrol",
  match = { class = "^(pavucontrol|org%.pulseaudio%.pavucontrol)$" },
  float = true,
  center = true,
  size = "(monitor_w*0.5) (monitor_h*0.55)",
})

wrule({
  name = "float-blueman",
  match = { class = "^(blueman-manager)$" },
  float = true,
  center = true,
  size = "640 480",
})

wrule({
  name = "float-nm-editor",
  match = { class = "^(nm-connection-editor)$" },
  float = true,
  center = true,
  size = "640 480",
})

wrule({
  name = "float-nwg-tools",
  match = { class = "^(nwg-displays|nwg-look)$" },
  float = true,
  center = true,
})

wrule({
  name = "float-calculator",
  match = { class = "^(qalculate-gtk)$" },
  float = true,
  center = true,
})

-- Picture-in-Picture videos
wrule({
  name = "pip-video",
  match = { title = "^[Pp]icture-in-[Pp]icture$" },
  float = true,
  pin = true,
  move = "72% 7%",
  size = "(monitor_w*0.25) (monitor_h*0.25)",
  keep_aspect_ratio = true,
})

-- File dialogs
wrule({
  name = "float-file-dialogs",
  match = { title = "^(Open File|Save File|Choose Files|Select a File)" },
  float = true,
  center = true,
})

-- Layer blur & animations
local blurred_layers = {
  { name = "layer-rofi", namespace = "rofi", animation = "slide" },
  { name = "layer-notifications", namespace = "notifications", animation = "slide" },
  { name = "layer-swaync-cc", namespace = "swaync-control-center" },
  { name = "layer-swaync-notif", namespace = "swaync-notification-window" },
  { name = "layer-logout", namespace = "logout_dialog" },
  { name = "layer-qs-overview", namespace = "quickshell:overview", ignore_alpha = 0.5 },
}

for _, spec in ipairs(blurred_layers) do
  lrule({
    name = spec.name,
    match = { namespace = spec.namespace },
    blur = true,
    ignore_alpha = spec.ignore_alpha or 0,
    animation = spec.animation,
  })
end
