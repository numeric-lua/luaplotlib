local plt = require("luaplotlib")

test("quiver and polar_quiver accept plural headwidth/linewidth aliases", function()
  local quiver = plt.figure()
  quiver:quiver({ 0, 1 }, { 0, 1 }, { 1, 1 }, { 1, -1 }, {
    headwidths = { 0.5, 1.5 },
    linewidths = { 1, 2 },
  })
  local qsvg = quiver:to_svg()
  assert_match(qsvg, 'class="quiver%-shaft"[^>]*stroke%-width="1"')
  assert_match(qsvg, 'class="quiver%-shaft"[^>]*stroke%-width="2"')
  local qstyle = quiver:to_scene().series[1].style
  assert_equal(qstyle.headwidths[2], 1.5)
  assert_equal(qstyle.linewidths[2], 2)
  assert_error("must match the number of vectors", function()
    plt.figure():quiver({0,1},{0,1},{1,1},{1,1},{ headwidths = { 0.5 } })
  end)
  assert_error("must match the number of vectors", function()
    plt.figure():quiver({0,1},{0,1},{1,1},{1,1},{ linewidths = { 1 } })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_quiver({ 0, 1 }, { 2, 3 }, { 1, 0 }, { 0, 1 }, {
    headwidths = { 0.5, 1.5 },
    linewidths = { 1, 2 },
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="polar%-quiver%-shaft"[^>]*stroke%-width="1"')
  assert_match(psvg, 'class="polar%-quiver%-shaft"[^>]*stroke%-width="2"')
  local pstyle = polar:to_scene().polar.series[1].style
  assert_equal(pstyle.headwidths[2], 1.5)
  assert_equal(pstyle.linewidths[2], 2)
  assert_error("must match the number of vectors", function()
    plt.figure():polar_quiver({0,1},{1,2},{1,1},{1,1},{ headwidths = { 0.5 } })
  end)
  assert_error("must match the number of vectors", function()
    plt.figure():polar_quiver({0,1},{1,2},{1,1},{1,1},{ linewidths = { 1 } })
  end)
end)

test("violin accepts extrema edge color scalar and table", function()
  local fig = plt.figure()
  fig:violinplot({ { 1, 2, 3 }, { 2, 3, 4 } }, {
    showextrema = true, extremaedgewidth = 1,
    extremaedgecolor = "#ff0000",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="violin%-extrema"[^>]*stroke="#ff0000"')
  assert_equal(fig:to_scene().series[1].style.extremaedgecolor, "#ff0000")
  assert_error("#RGB", function()
    plt.figure():violinplot({1,2},{ extremaedgecolor = "123" })
  end)

  local table_fig = plt.figure()
  table_fig:violinplot({ { 1, 2, 3 }, { 2, 3, 4 } }, {
    showextrema = true, extremaedgewidth = 1,
    extremaedgecolor = { "#ff0000", "#00ff00" },
  })
  local tsvg = table_fig:to_svg()
  assert_match(tsvg, 'class="violin%-extrema"[^>]*stroke="#ff0000"')
  assert_match(tsvg, 'class="violin%-extrema"[^>]*stroke="#00ff00"')
  assert_equal(table_fig:to_scene().series[2].style.extremaedgecolor,
    "#00ff00")
  assert_error("must have one entry per sample", function()
    plt.figure():violinplot({ {1,2}, {1,2} },
      { extremaedgecolor = { "#fff" } })
  end)
end)
