local plt = require("luaplotlib")

test("scatter and polar_scatter accept plural color and outline aliases", function()
  local fig = plt.figure()
  fig:scatter({ 1, 2 }, { 2, 3 }, {
    marker = "circle",
    colors = { "#ff0000", "#00ff00" },
    edgecolors = { "#111111", "#222222" },
    linewidths = { 1, 2 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="point"[^>]*fill="#ff0000"')
  assert_match(svg, 'class="point"[^>]*fill="#00ff00"')
  assert_match(svg, 'class="point"[^>]*stroke="#111111" stroke%-width="1"')
  assert_match(svg, 'class="point"[^>]*stroke="#222222" stroke%-width="2"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.colors[2], "#00ff00")
  assert_equal(style.edgecolors[2], "#222222")
  assert_equal(style.linewidths[2], 2)
  assert_error("must match the number of points", function()
    plt.figure():scatter({1,2},{1,2},{ colors = { "#fff" } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():scatter({1,2},{1,2},{ edgecolors = { "#fff" } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():scatter({1,2},{1,2},{ linewidths = { 1 } })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_scatter({ 0, 1 }, { 2, 3 }, {
    marker = "circle",
    colors = { "#ff0000", "#00ff00" },
    edgecolors = { "#111111", "#222222" },
    linewidths = { 1, 2 },
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="point"[^>]*fill="#ff0000"')
  assert_match(psvg, 'class="point"[^>]*fill="#00ff00"')
  assert_match(psvg, 'class="point"[^>]*stroke="#111111" stroke%-width="1"')
  assert_match(psvg, 'class="point"[^>]*stroke="#222222" stroke%-width="2"')
  local pstyle = polar:to_scene().polar.series[1].style
  assert_equal(pstyle.colors[2], "#00ff00")
  assert_equal(pstyle.edgecolors[2], "#222222")
  assert_equal(pstyle.linewidths[2], 2)
  assert_error("must match the number of points", function()
    plt.figure():polar_scatter({0,1},{1,2},{ colors = { "#fff" } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():polar_scatter({0,1},{1,2},{ edgecolors = { "#fff" } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():polar_scatter({0,1},{1,2},{ linewidths = { 1 } })
  end)
end)
