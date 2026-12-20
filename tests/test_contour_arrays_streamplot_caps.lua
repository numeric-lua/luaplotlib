local plt = require("luaplotlib")

test("Cartesian contour accepts per-level caps and joins", function()
  local fig = plt.figure()
  fig:contour({ { 0, 1, 2 }, { 1, 2, 1 }, { 2, 1, 0 } }, {
    levels = { 0.5, 1.5 },
    linecaps = { "round", "square" },
    linejoins = { "bevel", "round" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="contour%-segment"[^>]*stroke%-linecap="round" stroke%-linejoin="bevel"')
  assert_match(svg, 'class="contour%-segment"[^>]*stroke%-linecap="square" stroke%-linejoin="round"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.linecap, "round")
  assert_equal(scene.series[2].style.linejoin, "round")
  assert_error("must have one entry per level", function()
    plt.figure():contour({ { 0, 1 }, { 1, 0 } }, {
      levels = { 0.5, 1.5 }, linecaps = { "round" } })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():contour({ { 0, 1 }, { 1, 0 } }, {
      levels = { 0.5, 1.5 }, linecaps = { "round", "bad" } })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure():contour({ { 0, 1 }, { 1, 0 } }, {
      levels = { 0.5, 1.5 }, linejoins = { "round", "bad" } })
  end)
end)

test("polar contour accepts per-level caps and joins", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_contour({ { 0, 1, 2 }, { 1, 2, 1 }, { 2, 1, 0 } }, {
    levels = { 0.5, 1.5 },
    linecaps = { "butt", "round" },
    linejoins = { "miter", "bevel" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-contour%-line"[^>]*stroke%-linecap="butt" stroke%-linejoin="miter"')
  assert_match(svg, 'class="polar%-contour%-line"[^>]*stroke%-linecap="round" stroke%-linejoin="bevel"')
  local style = fig:to_scene().polar.contours[1].style
  assert_equal(style.linecaps[1], "butt")
  assert_equal(style.linejoins[2], "bevel")
  assert_error("must match the number of levels", function()
    local f = plt.figure(); f:polar_contour({ { 0, 1 }, { 1, 0 } },
      { levels = { 0.5, 1.5 }, linecaps = { "round" } })
  end)
  assert_error("must be miter, round, or bevel", function()
    local f = plt.figure(); f:polar_contour({ { 0, 1 }, { 1, 0 } },
      { levels = { 0.5, 1.5 }, linejoins = { "round", "bad" } })
  end)
end)

test("polar streamplot accepts stroke caps/joins and arrowhead joins", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_streamplot({ 0, 1, 2 }, { 1, 2, 3 }, {
    { 1, 1, 1 }, { 1, 1, 1 }, { 1, 1, 1 },
  }, {
    { 0.1, 0.1, 0.1 }, { 0.2, 0.2, 0.2 }, { 0.1, 0.1, 0.1 },
  }, {
    linecap = "butt", linejoin = "bevel",
    headedgecolor = "#000000", headedgewidth = 1,
    headlinejoin = "round",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-streamline%-path"[^>]*stroke%-linecap="butt" stroke%-linejoin="bevel"')
  assert_match(svg, 'class="polar%-stream%-arrow"[^>]*stroke%-linejoin="round"')
  local style = fig:to_scene().polar.series[1].style
  assert_equal(style.linecap, "butt")
  assert_equal(style.linejoin, "bevel")
  assert_equal(style.headlinejoin, "round")
  assert_error("must be round, butt, or square", function()
    local f = plt.figure(); f:polar_streamplot({0,1},{1,2},
      {{1,1},{1,1}},{{1,1},{1,1}},{ linecap = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    local f = plt.figure(); f:polar_streamplot({0,1},{1,2},
      {{1,1},{1,1}},{{1,1},{1,1}},{ linejoin = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    local f = plt.figure(); f:polar_streamplot({0,1},{1,2},
      {{1,1},{1,1}},{{1,1},{1,1}},{ headlinejoin = "bad" })
  end)
end)
