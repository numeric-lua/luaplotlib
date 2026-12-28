local plt = require("luaplotlib")

test("errorbar and polar_errorbar accept plural error arrays", function()
  local err = plt.figure()
  err:errorbar({ 1, 2 }, { 2, 3 }, { 0.2, 0.3 }, {
    ecolors = { "#ff0000", "#00ff00" },
    capsizes = { 2, 4 },
    elinewidths = { 1, 2 },
  })
  local esvg = err:to_svg()
  assert_match(esvg, 'class="errorbar"[^>]*stroke="#ff0000" stroke%-width="1"')
  assert_match(esvg, 'class="errorbar"[^>]*stroke="#00ff00" stroke%-width="2"')
  local estyle = err:to_scene().series[1].style
  assert_equal(estyle.ecolors[2], "#00ff00")
  assert_equal(estyle.capsizes[2], 4)
  assert_equal(estyle.elinewidths[2], 2)
  assert_error("must match the number of points", function()
    plt.figure():errorbar({1,2},{1,2},{0.1,0.1},{ ecolors = { "#fff" } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():errorbar({1,2},{1,2},{0.1,0.1},{ capsizes = { 2 } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():errorbar({1,2},{1,2},{0.1,0.1},{ elinewidths = { 1 } })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_errorbar({ 0, 1 }, { 2, 3 }, { 0.2, 0.3 }, {
    ecolors = { "#ff0000", "#00ff00" },
    capsizes = { 2, 4 },
    elinewidths = { 1, 2 },
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="polar%-errorbar polar%-errorbar%-r"[^>]*stroke="#ff0000" stroke%-width="1"')
  assert_match(psvg, 'class="polar%-errorbar polar%-errorbar%-r"[^>]*stroke="#00ff00" stroke%-width="2"')
  local pstyle = polar:to_scene().polar.series[1].style
  assert_equal(pstyle.ecolors[2], "#00ff00")
  assert_equal(pstyle.capsizes[2], 4)
  assert_equal(pstyle.elinewidths[2], 2)
  assert_error("must match the number of points", function()
    plt.figure():polar_errorbar({0,1},{1,2},{0.1,0.1},{ ecolors = { "#fff" } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():polar_errorbar({0,1},{1,2},{0.1,0.1},{ capsizes = { 2 } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():polar_errorbar({0,1},{1,2},{0.1,0.1},{ elinewidths = { 1 } })
  end)
end)
