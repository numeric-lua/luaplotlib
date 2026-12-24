local plt = require("luaplotlib")

test("errorbar caps accept independent alpha, cap style, and dash", function()
  local fig = plt.figure()
  fig:errorbar({ 1, 2 }, { 2, 3 }, { 0.2, 0.3 }, {
    erroralpha = 0.9, errorcapstyle = "butt",
    caplinealpha = 0.3,
    caplinealphas = { 0.2, 0.5 },
    caplinecapstyle = "square",
    caplinecapstyles = { "round", "square" },
    caplinelestyle = "dashed",
    caplinelestyles = { "dashed", "dotted" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="errorbar%-cap"[^>]*stroke%-opacity="0.2" stroke%-linecap="round" stroke%-dasharray="6 4"')
  assert_match(svg, 'class="errorbar%-cap"[^>]*stroke%-opacity="0.5" stroke%-linecap="square" stroke%-dasharray="2 3"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.caplinealpha, 0.3)
  assert_equal(style.caplinealphas[2], 0.5)
  assert_equal(style.caplinecapstyle, "square")
  assert_equal(style.caplinecapstyles[2], "square")
  assert_equal(style.caplinelestyle, "dashed")
  assert_equal(style.caplinelestyles[2], "dotted")
  assert_error("must be <= 1", function()
    plt.figure():errorbar({1},{1},{0.1},{ caplinealpha = 2 })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():errorbar({1},{1},{0.1},{ caplinecapstyle = "bad" })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    plt.figure():errorbar({1},{1},{0.1},{ caplinelestyle = "bad" })
  end)
  assert_error("must match the number of points", function()
    plt.figure():errorbar({1,2},{1,2},{0.1,0.1},{ caplinealphas = { 0.5 } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():errorbar({1,2},{1,2},{0.1,0.1},{ caplinecapstyles = { "round" } })
  end)
end)

test("polar errorbar caps accept independent alpha, cap style, and dash", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_errorbar({ 0, 1 }, { 2, 3 }, { 0.2, 0.3 }, {
    erroralpha = 0.9, errorcapstyle = "butt",
    caplinealpha = 0.3,
    caplinealphas = { 0.2, 0.5 },
    caplinecapstyle = "square",
    caplinecapstyles = { "round", "square" },
    caplinelestyle = "dashed",
    caplinelestyles = { "dashed", "dotted" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-errorbar%-cap"[^>]*stroke%-opacity="0.2" stroke%-linecap="round" stroke%-dasharray="6 4"')
  assert_match(svg, 'class="polar%-errorbar%-cap"[^>]*stroke%-opacity="0.5" stroke%-linecap="square" stroke%-dasharray="2 3"')
  local style = fig:to_scene().polar.series[1].style
  assert_equal(style.caplinealpha, 0.3)
  assert_equal(style.caplinealphas[2], 0.5)
  assert_equal(style.caplinecapstyle, "square")
  assert_equal(style.caplinecapstyles[2], "square")
  assert_equal(style.caplinelestyle, "dashed")
  assert_equal(style.caplinelestyles[2], "dotted")
  assert_error("must match the number of points", function()
    plt.figure():polar_errorbar({0,1},{1,2},{0.1,0.1},{ caplinelestyles = { "dashed" } })
  end)
end)
