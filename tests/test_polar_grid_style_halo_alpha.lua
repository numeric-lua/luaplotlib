local plt = require("luaplotlib")

local function polar_fig(opts)
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar({ 0, 1 }, { 2, 3 })
  fig:polar_axes_style(opts or {})
  return fig
end

test("polar grid direction widths and line styles override shared style", function()
  local fig = polar_fig({
    grid_width = 1.5, grid_linestyle = "solid",
    theta_grid_width = 2, r_grid_width = 3,
    theta_grid_linestyle = "dashed", r_grid_linestyle = "dotted",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-spoke"[^>]*stroke%-width="2" stroke%-dasharray="6 4"')
  assert_match(svg, 'class="polar%-circle"[^>]*stroke%-width="3" stroke%-dasharray="2 3"')
  local style = fig:to_scene().polar_axes_style
  assert_equal(style.theta_grid_width, 2)
  assert_equal(style.r_grid_width, 3)
  assert_equal(style.theta_grid_linestyle, "dashed")
  assert_equal(style.r_grid_linestyle, "dotted")
  assert_error("must be >= 0", function()
    polar_fig({ theta_grid_width = -1 })
  end)
  assert_error("must be >= 0", function()
    polar_fig({ r_grid_width = -1 })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    polar_fig({ theta_grid_linestyle = "bad" })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    polar_fig({ r_grid_linestyle = "bad" })
  end)
end)

test("polar tick halos accept per-axis alpha overrides", function()
  local fig = polar_fig({
    tick_haloalpha = 0.8,
    theta_tick_halocolor = "#ffffff", theta_tick_halowidth = 2,
    r_tick_halocolor = "#fef3c7", r_tick_halowidth = 2.5,
    theta_tick_haloalpha = 0.4, r_tick_haloalpha = 0.6,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="theta%-tick"[^>]*stroke%-opacity="0.4"')
  assert_match(svg, 'class="r%-tick"[^>]*stroke%-opacity="0.6"')
  local style = fig:to_scene().polar_axes_style
  assert_equal(style.theta_tick_haloalpha, 0.4)
  assert_equal(style.r_tick_haloalpha, 0.6)
  assert_error("must be <= 1", function()
    polar_fig({ theta_tick_haloalpha = 2 })
  end)
  assert_error("must be <= 1", function()
    polar_fig({ r_tick_haloalpha = 2 })
  end)
end)
