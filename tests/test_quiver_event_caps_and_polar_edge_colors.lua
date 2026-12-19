local plt = require("luaplotlib")

test("polar tick background outlines accept per-axis edge colors", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar({ 0, 1 }, { 2, 3 })
  fig:polar_axes_style({
    tick_backgroundcolor = "#ffffff",
    tick_backgroundedgecolor = "#000000", tick_backgroundedgewidth = 1,
    theta_tick_backgroundedgecolor = "#ff0000",
    r_tick_backgroundedgecolor = "#0000ff",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="theta%-tick%-background"[^>]*stroke="#ff0000"')
  assert_match(svg, 'class="r%-tick%-background"[^>]*stroke="#0000ff"')
  local style = fig:to_scene().polar_axes_style
  assert_equal(style.theta_tick_backgroundedgecolor, "#ff0000")
  assert_equal(style.r_tick_backgroundedgecolor, "#0000ff")
  assert_error("must be a #RGB", function()
    local f = plt.figure(); f:polar_axes_style({
      theta_tick_backgroundedgecolor = "123" })
  end)
  assert_error("must be a #RGB", function()
    local f = plt.figure(); f:polar_axes_style({
      r_tick_backgroundedgecolor = "123" })
  end)
end)

test("quiver accepts per-vector shaft cap styles", function()
  local fig = plt.figure()
  fig:quiver({ 1, 2 }, { 1, 1 }, { 0.5, 1 }, { 0.2, -0.3 }, {
    capstyles = { "round", "square" },
    shaftcolors = { "#ff0000", "#0000ff" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="quiver%-shaft"[^>]*stroke="#ff0000"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="quiver%-shaft"[^>]*stroke="#0000ff"[^>]*stroke%-linecap="square"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.capstyles[2], "square")
  assert_error("must match the number of vectors", function()
    plt.figure():quiver({1,2},{1,1},{1,1},{1,1},{ capstyles = { "round" } })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():quiver({1,2},{1,1},{1,1},{1,1},{ capstyles = { "round", "bad" } })
  end)
end)

test("polar quiver accepts per-vector shaft cap styles", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_quiver({ 0, 1 }, { 1, 2 }, { 0.5, 1 }, { 0.2, -0.3 }, {
    capstyles = { "butt", "square" },
    shaftcolors = { "#ff0000", "#0000ff" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-quiver%-shaft"[^>]*stroke="#ff0000"[^>]*stroke%-linecap="butt"')
  assert_match(svg, 'class="polar%-quiver%-shaft"[^>]*stroke="#0000ff"[^>]*stroke%-linecap="square"')
  assert_equal(fig:to_scene().polar.series[1].style.capstyles[2], "square")
  assert_error("must match the number of vectors", function()
    plt.figure():polar_quiver({0,1},{1,1},{1,1},{1,1},{ capstyles = { "round" } })
  end)
end)

test("eventplot accepts a scalar line cap style", function()
  local fig = plt.figure()
  fig:eventplot({ { 1, 2 }, { 2.5, 3.5 } }, { capstyle = "round" })
  local svg = fig:to_svg()
  assert_match(svg, 'class="event"[^>]*stroke%-linecap="round"')
  assert_equal(fig:to_scene().series[1].style.capstyle, "round")
  assert_error("must be round, butt, or square", function()
    plt.figure():eventplot({ 1, 2 }, { capstyle = "bad" })
  end)
end)
