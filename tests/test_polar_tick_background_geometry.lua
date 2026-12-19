local plt = require("luaplotlib")

local function polar_fig(opts)
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar({ 0, 1 }, { 2, 3 })
  fig:polar_axes_style(opts or {})
  return fig
end

test("polar tick backgrounds accept per-axis padding, corners, and edge width", function()
  local fig = polar_fig({
    tick_backgroundcolor = "#ffffff",
    tick_backgroundedgecolor = "#000000",
    tick_backgroundpad = 2, tick_backgroundcorner = 2,
    tick_backgroundedgewidth = 1,
    theta_tick_backgroundpad = 4, theta_tick_backgroundcorner = 5,
    theta_tick_backgroundedgewidth = 2,
    r_tick_backgroundpad = 6, r_tick_backgroundcorner = 7,
    r_tick_backgroundedgewidth = 3,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="theta%-tick%-background"[^>]*rx="5"[^>]*stroke%-width="2"')
  assert_match(svg, 'class="r%-tick%-background"[^>]*rx="7"[^>]*stroke%-width="3"')
  local style = fig:to_scene().polar_axes_style
  assert_equal(style.theta_tick_backgroundpad, 4)
  assert_equal(style.r_tick_backgroundpad, 6)
  assert_equal(style.theta_tick_backgroundcorner, 5)
  assert_equal(style.r_tick_backgroundcorner, 7)
  assert_equal(style.theta_tick_backgroundedgewidth, 2)
  assert_equal(style.r_tick_backgroundedgewidth, 3)
  assert_error("must be >= 0", function()
    polar_fig({ theta_tick_backgroundpad = -1 })
  end)
  assert_error("must be >= 0", function()
    polar_fig({ r_tick_backgroundpad = -1 })
  end)
  assert_error("must be >= 0", function()
    polar_fig({ theta_tick_backgroundcorner = -1 })
  end)
  assert_error("must be >= 0", function()
    polar_fig({ r_tick_backgroundcorner = -1 })
  end)
  assert_error("must be >= 0", function()
    polar_fig({ theta_tick_backgroundedgewidth = -1 })
  end)
  assert_error("must be >= 0", function()
    polar_fig({ r_tick_backgroundedgewidth = -1 })
  end)
end)
