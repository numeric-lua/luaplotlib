local plt = require("luaplotlib")

local function polar_fig(opts)
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar({ 0, 1 }, { 2, 3 })
  fig:polar_axes_style(opts or {})
  return fig
end

test("polar tick backgrounds accept per-axis color, alpha, and line style", function()
  local fig = polar_fig({
    tick_backgroundcolor = "#ffffff",
    tick_backgroundedgecolor = "#000000", tick_backgroundedgewidth = 1,
    tick_backgroundedgealpha = 0.6,
    theta_tick_backgroundcolor = "#ff0000", theta_tick_backgroundalpha = 0.4,
    theta_tick_backgroundlinestyle = "dashed",
    r_tick_backgroundcolor = "#0000ff", r_tick_backgroundalpha = 0.8,
    r_tick_backgroundlinestyle = "dotted",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="theta%-tick%-background"[^>]*fill="#ff0000" fill%-opacity="0.4"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="r%-tick%-background"[^>]*fill="#0000ff" fill%-opacity="0.8"[^>]*stroke%-dasharray="2 3"')
  local style = fig:to_scene().polar_axes_style
  assert_equal(style.theta_tick_backgroundcolor, "#ff0000")
  assert_equal(style.r_tick_backgroundcolor, "#0000ff")
  assert_equal(style.theta_tick_backgroundalpha, 0.4)
  assert_equal(style.r_tick_backgroundalpha, 0.8)
  assert_equal(style.theta_tick_backgroundlinestyle, "dashed")
  assert_equal(style.r_tick_backgroundlinestyle, "dotted")
  assert_error("must be a #RGB", function()
    polar_fig({ theta_tick_backgroundcolor = "123" })
  end)
  assert_error("must be a #RGB", function()
    polar_fig({ r_tick_backgroundcolor = "123" })
  end)
  assert_error("must be <= 1", function()
    polar_fig({ theta_tick_backgroundalpha = 2 })
  end)
  assert_error("must be <= 1", function()
    polar_fig({ r_tick_backgroundalpha = 2 })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    polar_fig({ theta_tick_backgroundlinestyle = "bad" })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    polar_fig({ r_tick_backgroundlinestyle = "bad" })
  end)
end)

test("polar per-axis tick backgrounds work without shared background color", function()
  local fig = polar_fig({
    tick_backgroundedgecolor = "#000000", tick_backgroundedgewidth = 1,
    r_tick_backgroundcolor = "#eef2ff", r_tick_backgroundalpha = 0.7,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="r%-tick%-background"[^>]*fill="#eef2ff" fill%-opacity="0.7"')
  assert_not_contains(svg, 'class="theta%-tick%-background"')
end)
