local plt = require("luaplotlib")

test("plot3 marker outlines accept per-point caps", function()
  local fig = plt.figure3d({ width = 480, height = 360 })
  fig:plot({ 1, 2, 3 }, { 1, 2, 3 }, { 1, 2, 3 }, {
    marker = "square", markeredgecolor = "#000000", markeredgewidth = 2,
    markeredgecap = "butt",
    markeredgecaps = { "round", "square", "round" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="line3d%-marker"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="line3d%-marker"[^>]*stroke%-linecap="square"')
  local style = fig:to_scene().series[1]
  assert_equal(style.markeredgecap, "butt")
  assert_equal(style.markeredgecaps[2], "square")
  assert_error("must be round, butt, or square", function()
    plt.figure3d():plot({1},{1},{1},{ markeredgecap = "bad" })
  end)
  assert_error("must have one entry per point", function()
    plt.figure3d():plot({1,2},{1,2},{1,2},{ markeredgecaps = { "round" } })
  end)
end)

test("violin extrema markers accept outline caps and alpha", function()
  local fig = plt.figure()
  fig:violinplot({ { 1, 2, 3 }, { 2, 3, 4 } }, {
    showextrema = true,
    extremaedgecolors = { "#000000", "#000000" }, extremaedgewidth = 2,
    extremaalphas = { 0.9, 0.9 },
    extremaedgecap = "butt",
    extremaedgecaps = { "round", "square" },
    extremaedgealpha = 0.5,
    extremaedgealphas = { 0.3, 0.7 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="violin%-extrema"[^>]*stroke%-opacity="0.3" stroke%-linecap="round"')
  assert_match(svg, 'class="violin%-extrema"[^>]*stroke%-opacity="0.7" stroke%-linecap="square"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.extremaedgecap, "round")
  assert_equal(scene.series[2].style.extremaedgecap, "square")
  assert_equal(scene.series[1].style.extremaedgealpha, 0.3)
  assert_equal(scene.series[2].style.extremaedgealpha, 0.7)
  assert_error("must be round, butt, or square", function()
    plt.figure():violinplot({1,2},{ extremaedgecap = "bad" })
  end)
  assert_error("must be <= 1", function()
    plt.figure():violinplot({1,2},{ extremaedgealpha = 2 })
  end)
  assert_error("must have one entry per sample", function()
    plt.figure():violinplot({ {1,2,3}, {1,2,3} },
      { extremaedgecaps = { "round" } })
  end)
end)
