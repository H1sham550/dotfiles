-- Core compositor, input, gesture, layout, and cursor settings

hl.config({
  general = {
    resize_on_border = true,
    layout = "dwindle",
  },
  dwindle = {
    preserve_split = true,
    smart_resizing = true,
    use_active_for_splits = true,
    smart_split = false,
    default_split_ratio = 1.0,
  },
  master = {
    new_status = "slave",
    orientation = "left",
    mfact = 0.55,
    smart_resizing = true,
    drop_at_cursor = true,
  },
  input = {
    kb_layout = "us",
    kb_model = "pc105+inet",
    repeat_rate = 50,
    repeat_delay = 300,
    sensitivity = 0,
    numlock_by_default = true,
    follow_mouse = 1,
    float_switch_override_focus = false,
    touchpad = {
      disable_while_typing = true,
      natural_scroll = true,
      tap_to_click = true,
    },
  },
  gestures = {
    workspace_swipe_distance = 300,
    workspace_swipe_invert = true,
    workspace_swipe_cancel_ratio = 0.5,
    workspace_swipe_create_new = true,
    workspace_swipe_direction_lock = true,
  },
  misc = {
    force_default_wallpaper = 0,
    disable_hyprland_logo = true,
    disable_splash_rendering = true,
    vrr = 0,
    mouse_move_enables_dpms = true,
    focus_on_activate = false,
    middle_click_paste = false,
    allow_session_lock_restore = true,
    on_focus_under_fullscreen = 1,
  },
  binds = {
    workspace_back_and_forth = true,
    allow_workspace_cycles = true,
  },
  xwayland = {
    enabled = true,
    force_zero_scaling = true,
  },
  render = {
    direct_scanout = 0,
  },
  cursor = {
    sync_gsettings_theme = true,
    no_hardware_cursors = 1, -- required for reliable cursor on NVIDIA hybrid setups
    enable_hyprcursor = true,
    no_warps = true,
    warp_on_change_workspace = 2,
    hide_on_key_press = true,
  },
})

-- Touchpad gestures
if hl.gesture then
  pcall(hl.gesture, { fingers = 3, direction = "horizontal", action = "workspace" })
  pcall(hl.gesture, { fingers = 4, direction = "down", action = "float" })
end
