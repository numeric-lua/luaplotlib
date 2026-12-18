local plt = require("luaplotlib")

local function grid_fig(opts)
  local fig = plt.figure()
  fig:plot({ 1, 2, 3 }, { 2, 3, 2 })
  fig:grid(true, opts or {})
  return fig
end

test("Cartesian grid accepts directional color/alpha overrides and cap style", function()
  local fig = grid_fig({
    color = "#999999", linewidth = 1,
    xcolor = "#ff0000", ycolor = "#0000ff",
    xalpha = 0.4, yalpha = 0.6,
    capstyle = "round", minor = true,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="grid"[^>]*stroke="#999999"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="grid%-minor"[^>]*stroke%-linecap="round"')
  assert_match(svg, '<line[^>]*stroke="#ff0000" stroke%-opacity="0.4"')
  assert_match(svg, '<line[^>]*stroke="#0000ff" stroke%-opacity="0.6"')
  assert_match(svg, 'class="minor%-grid%-line"[^>]*stroke="#ff0000" stroke%-opacity="0.4"')
  local scene = fig:to_scene()
  local style = scene.grid_style
  assert_equal(style.xcolor, "#ff0000")
  assert_equal(style.ycolor, "#0000ff")
  assert_equal(style.xalpha, 0.4)
  assert_equal(style.yalpha, 0.6)
  assert_equal(style.capstyle, "round")
  assert_error("must be a #RGB", function()
    grid_fig({ xcolor = "123" })
  end)
  assert_error("must be a #RGB", function()
    grid_fig({ ycolor = "123" })
  end)
  assert_error("must be <= 1", function()
    grid_fig({ xalpha = 2 })
  end)
  assert_error("must be <= 1", function()
    grid_fig({ yalpha = 2 })
  end)
  assert_error("must be round, butt, or square", function()
    grid_fig({ capstyle = "bad" })
  end)
end)
