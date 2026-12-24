local plt = require("luaplotlib")

test("plot3 accepts per-point line caps and joins", function()
  local fig = plt.figure3d({ width = 480, height = 360 })
  fig:plot({ 1, 2, 3 }, { 1, 2, 3 }, { 1, 2, 3 }, {
    linecap = "butt", linejoin = "miter",
    linecaps = { "round", "square", "round" },
    linejoins = { "round", "bevel", "round" },
  })
  local svg = fig:to_svg()
  assert_match(svg, '<line[^>]*stroke%-linecap="square"')
  assert_match(svg, '<line[^>]*stroke%-linejoin="bevel"')
  local style = fig:to_scene().series[1]
  assert_equal(style.linecap, "butt")
  assert_equal(style.linecaps[2], "square")
  assert_equal(style.linejoins[2], "bevel")
  assert_error("must have one entry per point", function()
    plt.figure3d():plot({1,2}, {1,2}, {1,2}, { linecaps = { "round" } })
  end)
  assert_error("must have one entry per point", function()
    plt.figure3d():plot({1,2}, {1,2}, {1,2}, { linejoins = { "round" } })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure3d():plot({1,2}, {1,2}, {1,2}, { linecaps = { "bad", "round" } })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure3d():plot({1,2}, {1,2}, {1,2}, { linejoins = { "bad", "round" } })
  end)
end)

test("polar streamplot accepts line alpha and arrow head styles", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_streamplot({ 0, 1 }, { 1, 2 },
    { { 1, 1 }, { 1, 1 } }, { { 0, 0 }, { 0, 0 } }, {
      arrows = true,
      alpha = 0.9,
      linealpha = 0.3,
      arrowalpha = 0.8,
      headedgealpha = 0.5,
      headedgecolor = "#000000", headedgewidth = 1,
      headlinestyle = "dashed",
    })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-streamline%-path"[^>]*stroke%-opacity="0.3"')
  assert_match(svg, 'class="polar%-stream%-arrow"[^>]*fill%-opacity="0.8"')
  assert_match(svg, 'class="polar%-stream%-arrow"[^>]*stroke%-opacity="0.5"')
  assert_match(svg, 'class="polar%-stream%-arrow"[^>]*stroke%-dasharray="6 4"')
  local style = fig:to_scene().polar.series[1].style
  assert_equal(style.linealpha, 0.3)
  assert_equal(style.headedgealpha, 0.5)
  assert_equal(style.headlinestyle, "dashed")
  assert_error("must be <= 1", function()
    plt.figure():polar_streamplot({0,1},{1,2},{{1,1},{1,1}},{{0,0},{0,0}},
      { linealpha = 2 })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    plt.figure():polar_streamplot({0,1},{1,2},{{1,1},{1,1}},{{0,0},{0,0}},
      { headlinestyle = "bad" })
  end)
end)
