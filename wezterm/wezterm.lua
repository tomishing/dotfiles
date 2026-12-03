local wezterm = require("wezterm")
local act = wezterm.action
local config = wezterm.config_builder()

-- Appearance
-- color_scheme is set by wezterm_theme.lua (change it via `wezterm-theme`).
config.font = wezterm.font_with_fallback {
    "JetBrains Mono",
    "Gen Shin Gothic",
}
config.font_size = 12
config.line_height = 1.05
config.default_cursor_style = "SteadyUnderline"
config.hide_tab_bar_if_only_one_tab = true
-- config.window_background_opacity = 0.95
config.window_padding = {
    left = 10,
    right = 0,
    top = 0,
    bottom = 0,
}

-- Behaviour
config.front_end = "OpenGL"
-- config.enable_wayland = true
config.check_for_updates = false
config.warn_about_missing_glyphs = false

-- Keys
config.leader = { key = "a", mods = "CTRL" }
config.keys = {
    -- Press Ctrl+A twice to send a literal Ctrl+A (start of line in the shell).
    {
        key = "a",
        mods = "LEADER|CTRL",
        action = act.SendKey { key = "a", mods = "CTRL" },
    },

    -- Panes: split
    {
        key = "d",
        mods = "CTRL|ALT",
        action = act.SplitVertical { domain = "CurrentPaneDomain" },
    },
    {
        key = "r",
        mods = "CTRL|ALT",
        action = act.SplitHorizontal { domain = "CurrentPaneDomain" },
    },

    -- Panes: rotate (Ctrl+Alt so Alt+b/Alt+n stay free for the shell)
    {
        key = "b",
        mods = "CTRL|ALT",
        action = act.RotatePanes "CounterClockwise",
    },
    {
        key = "n",
        mods = "CTRL|ALT",
        action = act.RotatePanes "Clockwise",
    },

    -- Panes: focus
    {
        key = "o",
        mods = "LEADER",
        action = act.ActivatePaneDirection "Next",
    },
    {
        key = "h",
        mods = "CTRL|ALT",
        action = act.ActivatePaneDirection "Left",
    },
    {
        key = "l",
        mods = "CTRL|ALT",
        action = act.ActivatePaneDirection "Right",
    },
    {
        key = "k",
        mods = "CTRL|ALT",
        action = act.ActivatePaneDirection "Up",
    },
    {
        key = "j",
        mods = "CTRL|ALT",
        action = act.ActivatePaneDirection "Down",
    },

    -- Panes: resize
    {
        key = "h",
        mods = "LEADER",
        action = act.AdjustPaneSize { "Left", 5 },
    },
    {
        key = "j",
        mods = "LEADER",
        action = act.AdjustPaneSize { "Down", 5 },
    },
    {
        key = "k",
        mods = "LEADER",
        action = act.AdjustPaneSize { "Up", 5 },
    },
    {
        key = "l",
        mods = "LEADER",
        action = act.AdjustPaneSize { "Right", 5 },
    },

    -- Tabs
    {
        key = "t",
        mods = "LEADER",
        action = act.SpawnTab "CurrentPaneDomain",
    },
    {
        key = "LeftArrow",
        mods = "LEADER",
        action = act.ActivateTabRelative(-1),
    },
    {
        key = "RightArrow",
        mods = "LEADER",
        action = act.ActivateTabRelative(1),
    },

    -- Workspaces
    {
        key = "9",
        mods = "ALT",
        action = act.ShowLauncherArgs {
            flags = "FUZZY|WORKSPACES|TABS",
            title = "Choose a workspace",
        },
    },
    -- Prompt for a name to use for a new workspace and switch to it.
    {
        key = "8",
        mods = "ALT",
        action = act.PromptInputLine {
            description = wezterm.format {
                { Attribute = { Intensity = "Bold" } },
                { Foreground = { AnsiColor = "Fuchsia" } },
                { Text = "Enter name for new workspace" },
            },
            action = wezterm.action_callback(function(window, pane, line)
                -- nil on Escape, "" on bare Enter: ignore both.
                if line and line ~= "" then
                    window:perform_action(act.SwitchToWorkspace { name = line }, pane)
                end
            end),
        },
    },

    -- Jump between shell prompts (needs OSC 133 shell integration)
    {
        key = "UpArrow",
        mods = "SHIFT",
        action = act.ScrollToPrompt(-1),
    },
    {
        key = "DownArrow",
        mods = "SHIFT",
        action = act.ScrollToPrompt(1),
    },
}

-- >>> wezterm-theme >>>
do
  local _wt_wz = require 'wezterm'
  local _wt_p = (_wt_wz.config_dir or '') .. '/wezterm_theme.lua'
  local _wt_f = io.open(_wt_p, 'r')
  if not _wt_f and _wt_wz.home_dir then
    _wt_p = _wt_wz.home_dir .. '/.config/wezterm/wezterm_theme.lua'
    _wt_f = io.open(_wt_p, 'r')
  end
  if _wt_f then
    _wt_f:close()
    local _wt_ok, _wt_m = pcall(dofile, _wt_p)
    if _wt_ok and type(_wt_m) == 'table' and type(_wt_m.apply) == 'function' then
      _wt_m.apply(config, _wt_wz)
    end
  end
end
-- <<< wezterm-theme <<<

return config
