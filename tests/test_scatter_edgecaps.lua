local plt = require("luaplotlib")

test("cartesian and polar scatter accept marker outline caps", function()
  local fig = plt.figure()
  fig:scatter({ 1, 2 }, { 2, 3 }, {
    edgecolor = "#000000", linewidth = 2,
    edgecap = "butt", edgecaps = { "round", "square" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="point"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="point"[^>]*stroke%-linecap="square"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.edgecap, "butt")
  assert_equal(style.edgecaps[2], "square")
  assert_error("must be round, butt, or square", function()
    plt.figure():scatter({1},{1},{ edgecap = "bad" })
  end)
  assert_error("must match the number of points", function()
    plt.figure():scatter({1,2},{1,2},{ edgecaps = { "round" } })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_scatter({ 0, 1 }, { 2, 3 }, {
    edgecolor = "#000000", linewidth = 2,
    edgecap = "butt", edgecaps = { "round", "square" },
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="point"[^>]*stroke%-linecap="round"')
  assert_match(psvg, 'class="point"[^>]*stroke%-linecap="square"')
  local pstyle = polar:to_scene().polar.series[1].style
  assert_equal(pstyle.edgecap, "butt")
  assert_equal(pstyle.edgecaps[1], "round")
  assert_error("must be round, butt, or square", function()
    plt.figure():polar_scatter({0},{1},{ edgecap = "bad" })
  end)
  assert_error("must match the number of points", function()
    plt.figure():polar_scatter({0,1},{1,2},{ edgecaps = { "round" } })
  end)
end)

test("3D scatter accepts marker outline caps", function()
  local fig = plt.figure3d({ width = 480, height = 360 })
  fig:scatter({ 1, 2 }, { 1, 2 }, { 1, 2 }, {
    edgecolor = "#000000", edgewidth = 2,
    edgecap = "butt", edgecaps = { "round", "square" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="scatter3d%-marker"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="scatter3d%-marker"[^>]*stroke%-linecap="square"')
  local style = fig:to_scene().series[1]
  assert_equal(style.edgecap, "butt")
  assert_equal(style.edgecaps[2], "square")
  assert_error("must be round, butt, or square", function()
    plt.figure3d():scatter({1},{1},{1},{ edgecap = "bad" })
  end)
  assert_error("must have one entry per point", function()
    plt.figure3d():scatter({1,2},{1,2},{1,2},{ edgecaps = { "round" } })
  end)
end)
