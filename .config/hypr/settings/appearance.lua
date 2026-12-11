hl.config({
  general = {
    border_size = 3,
    gaps_in = 5,
    gaps_out = 10,
    col = {
      active_border = {
        colors = {
          "rgba(b388ffff)",
          "rgba(72ecffff)",
          "rgba(ff74c6ff)",
        },
        angle = 45,
      },
      inactive_border = "rgba(462970cc)",
    },
  },

  decoration = {
    rounding = 0,
    active_opacity = 0.96,
    inactive_opacity = 0.90,

    dim_inactive = true,
    dim_strength = 0.12,

    blur = {
      enabled = true,
      size = 5,
      passes = 2,
      ignore_opacity = true,
      new_optimizations = true,
      xray = false,
      noise = 0.015,
      contrast = 0.90,
      brightness = 0.85,
      vibrancy = 0.12,
    },

    shadow = {
      enabled = true,
      range = 10,
      render_power = 2,
      color = "rgba(140824cc)",
      color_inactive = "rgba(14082466)",
      offset = { 4, 4 },
      scale = 1.0,
    },
  },
})
