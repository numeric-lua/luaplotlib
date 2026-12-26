local plt = require("luaplotlib")

test("errorbar, polar_errorbar, and stem accept plural marker arrays", function()
  local err = plt.figure()
  err:errorbar({ 1, 2 }, { 2, 3 }, { 0.2, 0.3 }, {
    marker = "circle", alpha = 0.95,
    markerfacecolors = { "#ffffff", "#000000" },
  })
  local esvg = err:to_svg()
  assert_match(esvg, 'class="marker"[^>]*fill="#ffffff"')
  assert_match(esvg, 'class="marker"[^>]*fill="#000000"')
  assert_equal(err:to_scene().series[1].style.markerfacecolors[2], "#000000")
  assert_error("must match the number of points", function()
    plt.figure():errorbar({1,2},{1,2},{0.1,0.1},{ markerfacecolors = { "#fff" } })
  end)

  local perr = plt.figure({ width = 480, height = 480 })
  perr:polar_errorbar({ 0, 1 }, { 2, 3 }, { 0.2, 0.3 }, {
    marker = "circle", alpha = 0.95,
    markerfacecolors = { "#ffffff", "#000000" },
    markeredgecolors = { "#ff0000", "#00ff00" },
    markeredgewidths = { 1, 2 },
  })
  local psvg = perr:to_svg()
  assert_match(psvg, 'class="marker"[^>]*fill="#ffffff"')
  assert_match(psvg, 'class="marker"[^>]*stroke="#ff0000" stroke%-width="1"')
  assert_match(psvg, 'class="marker"[^>]*stroke="#00ff00" stroke%-width="2"')
  local pstyle = perr:to_scene().polar.series[1].style
  assert_equal(pstyle.markerfacecolors[2], "#000000")
  assert_equal(pstyle.markeredgecolors[2], "#00ff00")
  assert_equal(pstyle.markeredgewidths[2], 2)
  assert_error("must match the number of points", function()
    plt.figure():polar_errorbar({0,1},{1,2},{0.1,0.1},{ markerfacecolors = { "#fff" } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():polar_errorbar({0,1},{1,2},{0.1,0.1},{ markeredgecolors = { "#fff" } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():polar_errorbar({0,1},{1,2},{0.1,0.1},{ markeredgewidths = { 1 } })
  end)

  local stem = plt.figure()
  stem:stem({ 1, 2 }, { 2, 3 }, {
    marker = "circle", alpha = 0.95,
    markerfacecolors = { "#ffffff", "#000000" },
  })
  local ssvg = stem:to_svg()
  assert_match(ssvg, 'class="stem%-marker"[^>]*fill="#ffffff"')
  assert_match(ssvg, 'class="stem%-marker"[^>]*fill="#000000"')
  assert_equal(stem:to_scene().series[1].style.markerfacecolors[2], "#000000")
  assert_error("must match the number of points", function()
    plt.figure():stem({1,2},{1,2},{ markerfacecolors = { "#fff" } })
  end)
end)
