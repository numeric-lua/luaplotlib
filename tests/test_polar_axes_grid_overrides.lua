local plt = require("luaplotlib")

local function polar_fig(opts)
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar({ 0, 1 }, { 2, 3 })
  fig:polar_axes_style(opts or {})
  return fig
end

test("polar grid accepts per-direction color/alpha and cap style", function()
  local fig = polar_fig({
    theta_grid_color = "#ff0000", r_grid_color = "#0000ff",
    theta_grid_alpha = 0.4, r_grid_alpha = 0.6,
    grid_capstyle = "round",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-grid"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="polar%-spoke"[^>]*stroke="#ff0000" stroke%-opacity="0.4"')
  assert_match(svg, 'class="polar%-circle"[^>]*stroke="#0000ff" stroke%-opacity="0.6"')
  local style = fig:to_scene().polar_axes_style
  assert_equal(style.theta_grid_color, "#ff0000")
  assert_equal(style.r_grid_color, "#0000ff")
  assert_equal(style.theta_grid_alpha, 0.4)
  assert_equal(style.r_grid_alpha, 0.6)
  assert_equal(style.grid_capstyle, "round")
  assert_error("must be a #RGB", function()
    polar_fig({ theta_grid_color = "123" })
  end)
  assert_error("must be a #RGB", function()
    polar_fig({ r_grid_color = "123" })
  end)
  assert_error("must be <= 1", function()
    polar_fig({ theta_grid_alpha = 2 })
  end)
  assert_error("must be <= 1", function()
    polar_fig({ r_grid_alpha = 2 })
  end)
  assert_error("must be round, butt, or square", function()
    polar_fig({ grid_capstyle = "bad" })
  end)
end)

test("polar grid per-direction overrides fall back to shared style", function()
  local fig = polar_fig({ grid_color = "#123456", grid_alpha = 0.5,
    theta_grid_color = "#abcdef" })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-spoke"[^>]*stroke="#abcdef"')
  assert_match(svg, 'class="polar%-circle"[^>]*cx=')
  assert_not_contains(svg, 'class="polar-circle"[^>]*stroke="#abcdef"')
end)
