{ config, pkgs, ... }: {
  home.file = {
    ".config/wezterm/wezterm.lua".text = ''
      local wezterm = require("wezterm")
      local config = wezterm.config_builder()

      -- workaround
      -- config.front_end="WebGpu"
      -- config.enable_wayland = false

      config.initial_cols = 100
      config.initial_rows = 35
      config.font = wezterm.font 'CodeNewRoman Nerd Font'
      config.font_size = 16.0
      -- config.default_cursor_style = 'BlinkingBlock'

      config.color_schemes = {
        ["Mirodark"] = {
          foreground = "#d0d0d0",
          background = "#1c1c1c",
          cursor_bg = "#d0d0d0",
          cursor_fg = "#1c1c1c",
          cursor_border = "#d0d0d0",
          selection_fg = "#ffffff",
          selection_bg = "#4a4a4a",
          ansi = { "#1c1c1c", "#af5f5f", "#5f875f", "#87875f", "#5f87af", "#875f87", "#5f8787", "#d0d0d0" },
          brights = { "#4a4a4a", "#ff8700", "#87af87", "#ffffaf", "#87afd7", "#af87af", "#87afd7", "#ffffff" },
        },
      }

      -- config.color_scheme = 'Monokai Remastered'
      config.color_scheme = "Mirodark"

      config.window_background_opacity = 0.9
      config.enable_tab_bar = false
      config.colors = {
        background = '#191919',
      }

      return config
    '';
  };
}
