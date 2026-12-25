local plt = require("luaplotlib")

test("ecdf and boxplot/violin mean markers accept outline caps", function()
  local fig = plt.figure()
  fig:ecdf({ 1, 2, 3 }, {
    marker = "square", markeredgecolor = "#000000",
    markeredgecap = "butt",
    markeredgecaps = { "round", "square", "round" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="marker"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="marker"[^>]*stroke%-linecap="square"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.markeredgecap, "butt")
  assert_equal(style.markeredgecaps[2], "square")
  assert_error("must be round, butt, or square", function()
    plt.figure():ecdf({1,2},{ markeredgecap = "bad" })
  end)
  assert_error("must match the number of points", function()
    plt.figure():ecdf({1,2},{ markeredgecaps = { "round" } })
  end)

  local box = plt.figure()
  box:boxplot({ { 1, 2, 3, 100 }, { 2, 3, 4, 200 } }, {
    showmeans = true, meanline = false,
    meanmarker = "circle", meanmarkeredgecolors = { "#000000", "#000000" },
    meanmarkeredgecap = "butt",
    meanmarkeredgecaps = { "round", "square" },
    flier_edgecolor = "#000000", flier_edgecap = "butt",
    flier_edgecaps = { "round", "square" },
  })
  local bsvg = box:to_svg()
  assert_match(bsvg, 'class="box%-mean%-marker"[^>]*stroke%-linecap="round"')
  assert_match(bsvg, 'class="box%-mean%-marker"[^>]*stroke%-linecap="square"')
  assert_match(bsvg, 'class="box%-outlier"[^>]*stroke%-linecap="round"')
  assert_match(bsvg, 'class="box%-outlier"[^>]*stroke%-linecap="square"')
  local bscene = box:to_scene()
  assert_equal(bscene.series[1].style.meanmarkeredgecap, "round")
  assert_equal(bscene.series[2].style.meanmarkeredgecap, "square")
  assert_equal(bscene.series[1].flier_edgecap, "round")
  assert_equal(bscene.series[2].flier_edgecap, "square")
  assert_error("must be round, butt, or square", function()
    plt.figure():boxplot({1,2},{ meanmarkeredgecap = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():boxplot({1,2},{ flier_edgecap = "bad" })
  end)

  local violin = plt.figure()
  violin:violinplot({ { 1, 2, 3 }, { 2, 3, 4 } }, {
    showmeans = true, meanline = false,
    meanmarker = "circle", meanmarkeredgecolors = { "#000000", "#000000" },
    meanmarkeredgecap = "butt",
    meanmarkeredgecaps = { "square", "round" },
  })
  local vsvg = violin:to_svg()
  assert_match(vsvg, 'class="violin%-mean%-marker"[^>]*stroke%-linecap="square"')
  assert_match(vsvg, 'class="violin%-mean%-marker"[^>]*stroke%-linecap="round"')
  local vscene = violin:to_scene()
  assert_equal(vscene.series[1].style.meanmarkeredgecap, "square")
  assert_equal(vscene.series[2].style.meanmarkeredgecap, "round")
  assert_error("must be round, butt, or square", function()
    plt.figure():violinplot({1,2},{ meanmarkeredgecap = "bad" })
  end)
end)
