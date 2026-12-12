local plt = require("luaplotlib")

local function polar_fig(opts)
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_scatter({ 0, 1, 2 }, { 2, 3, 4 })
  fig:polar_axes_style(opts or {
    tick_backgroundcolor = "#fff7ed", tick_backgroundalpha = 0.8,
    tick_backgroundpad = 4, tick_backgroundcorner = 5,
    tick_backgroundedgecolor = "#c2410c", tick_backgroundedgewidth = 2,
  })
  return fig
end

test("polar tick labels accept styled background boxes", function()
  local fig = polar_fig()
  local svg = fig:to_svg()
  local theta = select(2, svg:gsub('class="theta%-tick%-background"', ""))
  local radius = select(2, svg:gsub('class="r%-tick%-background"', ""))
  assert_true(theta >= 3)
  assert_true(radius >= 2)
  assert_match(svg, 'class="theta%-tick%-background"[^>]*rx="5" fill="#fff7ed" fill%-opacity="0.8" stroke="#c2410c" stroke%-width="2"')
  local scene = fig:to_scene().polar_axes_style
  assert_equal(scene.tick_backgroundcolor, "#fff7ed")
  assert_equal(scene.tick_backgroundalpha, 0.8)
  assert_equal(scene.tick_backgroundpad, 4)
  assert_equal(scene.tick_backgroundcorner, 5)
  assert_equal(scene.tick_backgroundedgecolor, "#c2410c")
  assert_equal(scene.tick_backgroundedgewidth, 2)
  assert_error("tick_backgroundcolor must be a", function()
    polar_fig({ tick_backgroundcolor = "123" })
  end)
  assert_error("must be <= 1", function()
    polar_fig({ tick_backgroundalpha = 2 })
  end)
  assert_error("must be >= 0", function()
    polar_fig({ tick_backgroundpad = -1 })
  end)
  assert_error("must be >= 0", function()
    polar_fig({ tick_backgroundcorner = -1 })
  end)
  assert_error("tick_backgroundedgecolor must be a", function()
    polar_fig({ tick_backgroundedgecolor = "123" })
  end)
  assert_error("must be >= 0", function()
    polar_fig({ tick_backgroundedgewidth = -1 })
  end)
end)
