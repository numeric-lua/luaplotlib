local plt = require("luaplotlib")

test("plot, polar, errorbar, polar errorbar, and stem marker outlines accept caps", function()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 2, 3 }, {
    marker = "circle", markeredgecolor = "#000000", markeredgewidth = 2,
    markeredgecap = "butt", markeredgecaps = { "round", "square" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="marker"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="marker"[^>]*stroke%-linecap="square"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.markeredgecap, "butt")
  assert_equal(style.markeredgecaps[2], "square")
  assert_error("must be round, butt, or square", function()
    plt.figure():plot({1},{1},{ markeredgecap = "bad" })
  end)
  assert_error("must match the number of points", function()
    plt.figure():plot({1,2},{1,2},{ markeredgecaps = { "round" } })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar({ 0, 1 }, { 2, 3 }, {
    marker = "circle", markeredgecolor = "#000000", markeredgewidth = 2,
    markeredgecap = "butt", markeredgecaps = { "round", "square" },
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="marker"[^>]*stroke%-linecap="round"')
  assert_match(psvg, 'class="marker"[^>]*stroke%-linecap="square"')
  local pstyle = polar:to_scene().polar.series[1].style
  assert_equal(pstyle.markeredgecap, "butt")
  assert_equal(pstyle.markeredgecaps[1], "round")

  local err = plt.figure()
  err:errorbar({ 1, 2 }, { 2, 3 }, { 0.2, 0.3 }, {
    markeredgecolor = "#000000", markeredgewidth = 2,
    markeredgecap = "butt", markeredgecaps = { "round", "square" },
  })
  local esvg = err:to_svg()
  assert_match(esvg, 'class="marker"[^>]*stroke%-linecap="round"')
  assert_match(esvg, 'class="marker"[^>]*stroke%-linecap="square"')
  local estyle = err:to_scene().series[1].style
  assert_equal(estyle.markeredgecap, "butt")
  assert_equal(estyle.markeredgecaps[2], "square")

  local perr = plt.figure({ width = 480, height = 480 })
  perr:polar_errorbar({ 0, 1 }, { 2, 3 }, { 0.2, 0.3 }, {
    markeredgecolor = "#000000", markeredgewidth = 2,
    markeredgecap = "butt", markeredgecaps = { "round", "square" },
  })
  local pesvg = perr:to_svg()
  assert_match(pesvg, 'class="marker"[^>]*stroke%-linecap="round"')
  assert_match(pesvg, 'class="marker"[^>]*stroke%-linecap="square"')
  local perrstyle = perr:to_scene().polar.series[1].style
  assert_equal(perrstyle.markeredgecap, "butt")
  assert_equal(perrstyle.markeredgecaps[2], "square")

  local stem = plt.figure()
  stem:stem({ 1, 2 }, { 2, 3 }, {
    marker = "circle", markeredgecolor = "#000000", markeredgewidth = 2,
    markeredgecap = "butt", markeredgecaps = { "round", "square" },
  })
  local ssvg = stem:to_svg()
  assert_match(ssvg, 'class="stem%-marker"[^>]*stroke%-linecap="round"')
  assert_match(ssvg, 'class="stem%-marker"[^>]*stroke%-linecap="square"')
  local sstyle = stem:to_scene().series[1].style
  assert_equal(sstyle.markeredgecap, "butt")
  assert_equal(sstyle.markeredgecaps[2], "square")
  assert_error("must be round, butt, or square", function()
    plt.figure():stem({1},{1},{ markeredgecap = "bad" })
  end)
  assert_error("must match the number of points", function()
    plt.figure():stem({1,2},{1,2},{ markeredgecaps = { "round" } })
  end)
end)
