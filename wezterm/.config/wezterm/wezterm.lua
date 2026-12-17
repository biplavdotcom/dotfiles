-- ~/.config/wezterm/wezterm.lua
-- JetBrains Mono + Catppuccin Mocha, unixporn-flavoured (solid window, hidden
-- titlebar, custom tab pills, nerd-font icons). Low-power tuned: no blur or
-- transparency, integrated GPU, capped fps, steady cursor.
-- Style cues borrowed from KevinSilvester/wezterm-config and other r/unixporn dots.

local wezterm = require('wezterm')
local act = wezterm.action

local config = wezterm.config_builder()

-- Catppuccin Mocha palette (https://github.com/catppuccin/catppuccin)
local c = {
  crust = '#11111b',
  mantle = '#181825',
  base = '#1e1e2e',
  surface0 = '#313244',
  surface1 = '#45475a',
  surface2 = '#585b70',
  subtext0 = '#a6adc8',
  subtext1 = '#bac2de',
  text = '#cdd6f4',
  rosewater = '#f5e0dc',
  pink = '#f5c2e7',
  mauve = '#cba6f7',
  red = '#f38ba8',
  yellow = '#f9e2af',
  green = '#a6e3a1',
  teal = '#94e2d5',
  blue = '#89b4fa',
}

------------------------------------------------------------------------
-- Font: JetBrains Mono (Nerd Font build, installed in ~/Library/Fonts)
------------------------------------------------------------------------
config.font = wezterm.font({
  family = 'JetBrainsMono Nerd Font',
  weight = 'Medium',
  harfbuzz_features = { 'calt=1', 'liga=1' }, -- keep coding ligatures
})
config.font_size = 13.0

------------------------------------------------------------------------
-- Theme: Catppuccin Mocha, spelled out in full so the palette is applied
-- unconditionally (instead of relying on color_scheme + partial override).
------------------------------------------------------------------------
config.colors = {
  foreground = c.text,
  background = c.base,
  cursor_bg = c.rosewater,
  cursor_fg = c.crust,
  cursor_border = c.rosewater,
  selection_bg = c.surface2,
  selection_fg = c.text,
  split = c.surface1,
  scrollbar_thumb = c.surface1,

  -- ANSI 0-7 (normal)
  ansi = {
    c.surface1, -- black
    c.red, -- red
    c.green, -- green
    c.yellow, -- yellow
    c.blue, -- blue
    c.pink, -- magenta
    c.teal, -- cyan
    c.subtext1, -- white
  },
  -- ANSI 8-15 (bright)
  brights = {
    c.surface2, -- bright black
    c.red,
    c.green,
    c.yellow,
    c.blue,
    c.pink,
    c.teal,
    c.subtext0, -- bright white
  },

  tab_bar = {
    -- Solid bar (no transparency): reads as a deliberate strip above the
    -- terminal, matching the pill gap painted in format-tab-title below.
    background = c.mantle,
    inactive_tab_edge = c.mantle,
    active_tab = { bg_color = c.mauve, fg_color = c.crust, intensity = 'Bold' },
    inactive_tab = { bg_color = c.surface0, fg_color = c.subtext0 },
    inactive_tab_hover = { bg_color = c.surface1, fg_color = c.text },
    new_tab = { bg_color = c.mantle, fg_color = c.subtext0 },
    new_tab_hover = { bg_color = c.surface0, fg_color = c.text },
  },
}

------------------------------------------------------------------------
-- Window
------------------------------------------------------------------------
-- Opaque, no blur, and no macOS window shadow. Transparency + blur force the
-- compositor to redraw and blur the backdrop every frame, but the window shadow
-- is the bigger problem on Intel integrated graphics: macOS re-composites the
-- shadow on every live-resize frame and during Mission Control / Stage Manager
-- animations, causing multi-hundred-ms stutters. Note that opacity 1.0 keeps the
-- shadow enabled, so it must be disabled explicitly with
-- MACOS_FORCE_DISABLE_SHADOW (see wezterm#2669 and #5524).
config.window_background_opacity = 1.0
config.macos_window_background_blur = 0
config.window_decorations = 'INTEGRATED_BUTTONS|RESIZE|MACOS_FORCE_DISABLE_SHADOW' -- hidden titlebar, traffic lights only
-- The tab bar keeps its height even with a single tab, so the top padding is
-- reduced to keep the single-tab window looking the same as before.
config.window_padding = { left = 14, right = 14, top = 6, bottom = 14 }
config.inactive_pane_hsb = { saturation = 0.9, brightness = 0.7 }
config.enable_scroll_bar = false

------------------------------------------------------------------------
-- Cursor / rendering
------------------------------------------------------------------------
-- Steady cursor: a blinking/eased cursor redraws constantly even when idle.
config.default_cursor_style = 'SteadyBlock'
-- Animations (bell fade, cursor transitions) capped low so nothing animates
-- smoothly/heavily; max_fps stays 60 so typing and window resize redraws
-- remain fluid rather than choppy.
config.animation_fps = 10
config.max_fps = 60
-- OpenGL, not WebGpu: this machine has only an integrated Intel Iris GPU
-- (no discrete GPU to save power from), and WebGpu reconfigures its surface
-- and texture atlas on every resize step, making window dragging stutter.
-- OpenGL resizes natively and smoothly; the power savings above (opaque, no
-- blur, 60 fps, steady cursor) are what actually keep consumption down.
config.front_end = 'OpenGL'
config.underline_thickness = '1.5pt'

------------------------------------------------------------------------
-- Tab bar: flat pill tabs using nerd-font icons
------------------------------------------------------------------------
config.enable_tab_bar = true
config.use_fancy_tab_bar = false
-- Keep the tab bar mounted even with one tab: it is the native macOS
-- double-click-to-zoom/drag region, and format-tab-title still draws its
-- (active) pill against the solid mantle bar.
config.hide_tab_bar_if_only_one_tab = false
config.show_new_tab_button_in_tab_bar = false
config.tab_max_width = 32
config.switch_to_last_active_tab_when_closing_tab = true

wezterm.on('format-tab-title', function(tab, _tabs, _panes, _config, hover, max_width)
  local title = tab.tab_title
  if not title or #title == 0 then
    title = tab.active_pane.title
  end

  local icon = tab.tab_index == 0 and wezterm.nerdfonts.dev_terminal
    or wezterm.nerdfonts.fa_folder
  local label = (' %s %d: %s '):format(icon, tab.tab_index + 1, title)
  label = wezterm.truncate_right(label, max_width - 2)

  local bg, fg = c.surface0, c.subtext0
  if tab.is_active then
    bg, fg = c.mauve, c.crust
  elseif hover then
    bg, fg = c.surface1, c.text
  end

  return {
    { Background = { Color = c.mantle } },
    { Background = { Color = bg } },
    { Foreground = { Color = fg } },
    { Attribute = { Intensity = tab.is_active and 'Bold' or 'Normal' } },
    { Text = label },
    { Background = { Color = c.mantle } },
    { Text = ' ' },
  }
end)

------------------------------------------------------------------------
-- Behaviour
------------------------------------------------------------------------
config.automatically_reload_config = true
config.scrollback_lines = 5000
config.audible_bell = 'Disabled'
-- No animated bell flash either: instant on/off instead of a fade.
config.visual_bell = { fade_in_duration_ms = 0, fade_out_duration_ms = 0 }
config.adjust_window_size_when_changing_font_size = false
config.window_close_confirmation = 'NeverPrompt'
config.command_palette_bg_color = c.base
config.command_palette_fg_color = c.text
config.command_palette_font_size = 13.0

------------------------------------------------------------------------
-- Keys
------------------------------------------------------------------------
config.keys = {
  -- word / line movement that respect the shell
  { key = 'LeftArrow', mods = 'OPT', action = act.SendString('\x1bb') },
  { key = 'RightArrow', mods = 'OPT', action = act.SendString('\x1bf') },
  { key = 'LeftArrow', mods = 'CMD', action = act.SendString('\x01') },
  { key = 'RightArrow', mods = 'CMD', action = act.SendString('\x05') },
  { key = 'Backspace', mods = 'CMD', action = act.SendString('\x15') },

  -- splits
  { key = 'd', mods = 'CMD', action = act.SplitHorizontal({ domain = 'CurrentPaneDomain' }) },
  { key = 'd', mods = 'CMD|SHIFT', action = act.SplitVertical({ domain = 'CurrentPaneDomain' }) },

  -- pane navigation
  { key = 'h', mods = 'CMD|OPT', action = act.ActivatePaneDirection('Left') },
  { key = 'l', mods = 'CMD|OPT', action = act.ActivatePaneDirection('Right') },
  { key = 'k', mods = 'CMD|OPT', action = act.ActivatePaneDirection('Up') },
  { key = 'j', mods = 'CMD|OPT', action = act.ActivatePaneDirection('Down') },
  { key = 'z', mods = 'CMD|OPT', action = act.TogglePaneZoomState },

  -- font size
  { key = '=', mods = 'CMD', action = act.IncreaseFontSize },
  { key = '-', mods = 'CMD', action = act.DecreaseFontSize },
  { key = '0', mods = 'CMD', action = act.ResetFontSize },
}

return config
