local plt = require("luaplotlib")

local function grid_fig(opts)
  local fig = plt.figure()
  fig:plot({ 1, 2, 3 }, { 2, 3, 2 })
  fig:grid(true, opts or {})
  return fig
end

test("minor Cartesian grid accepts directional overrides and cap style", function()
  local fig = grid_fig({
    color = "#999999", minor = true,
    xcolor = "#111111", ycolor = "#222222",
    xalpha = 0.8, yalpha = 0.9, capstyle = "round",
    minor_xcolor = "#ff0000", minor_ycolor = "#0000ff",
    minor_xalpha = 0.3, minor_yalpha = 0.7,
    minor_capstyle = "square",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="grid"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="grid%-minor"[^>]*stroke%-linecap="square"')
  assert_match(svg, 'class="minor%-grid%-line"[^>]*stroke="#ff0000" stroke%-opacity="0.3"')
  assert_match(svg, 'class="minor%-grid%-line"[^>]*stroke="#0000ff" stroke%-opacity="0.7"')
  local scene = fig:to_scene()
  local style = scene.minor_grid_style
  assert_equal(style.xcolor, "#ff0000")
  assert_equal(style.ycolor, "#0000ff")
  assert_equal(style.xalpha, 0.3)
  assert_equal(style.yalpha, 0.7)
  assert_equal(style.capstyle, "square")
  assert_error("must be a #RGB", function()
    grid_fig({ minor = true, minor_xcolor = "123" })
  end)
  assert_error("must be a #RGB", function()
    grid_fig({ minor = true, minor_ycolor = "123" })
  end)
  assert_error("must be <= 1", function()
    grid_fig({ minor = true, minor_xalpha = 2 })
  end)
  assert_error("must be <= 1", function()
    grid_fig({ minor = true, minor_yalpha = 2 })
  end)
  assert_error("must be round, butt, or square", function()
    grid_fig({ minor = true, minor_capstyle = "bad" })
  end)
end)

test("minor Cartesian grid directional styles fall back to major overrides", function()
  local fig = grid_fig({
    minor = true, xcolor = "#aa0000", ycolor = "#00aa00",
    xalpha = 0.5, yalpha = 0.6, capstyle = "round",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="minor%-grid%-line"[^>]*stroke="#aa0000" stroke%-opacity="0.5"')
  assert_match(svg, 'class="minor%-grid%-line"[^>]*stroke="#00aa00" stroke%-opacity="0.6"')
  assert_match(svg, 'class="grid%-minor"[^>]*stroke%-linecap="round"')
  local style = fig:to_scene().minor_grid_style
  assert_equal(style.xcolor, "#aa0000")
  assert_equal(style.capstyle, "round")
end)
