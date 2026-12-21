local plt = require("luaplotlib")

test("2-D plot markers accept dashed outlines and per-point styles", function()
  local fig = plt.figure()
  fig:plot({ 1, 2, 3 }, { 2, 3, 2 }, {
    marker = "square", markeredgecolor = "#000000",
    markeredgelinestyle = "dashed",
    markeredgelinestyles = { "dashed", "dotted", "none" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="marker"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="marker"[^>]*stroke%-dasharray="2 3"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.markeredgelinestyle, "dashed")
  assert_equal(style.markeredgelinestyles[2], "dotted")

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar({ 0, 1 }, { 2, 3 }, {
    marker = "square", markeredgecolor = "#000000",
    markeredgelinestyle = "dotted",
    markeredgelinestyles = { "dashed", "dotted" },
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="marker"[^>]*stroke%-dasharray="6 4"')
  assert_match(psvg, 'class="marker"[^>]*stroke%-dasharray="2 3"')
  local pstyle = polar:to_scene().polar.series[1].style
  assert_equal(pstyle.markeredgelinestyle, "dotted")
  assert_equal(pstyle.markeredgelinestyles[1], "dashed")
  assert_error("must be solid, dashed, dotted, or none", function()
    plt.figure():plot({1,2},{2,3},{ markeredgelinestyle = "bad" })
  end)
  assert_error("must match the number of points", function()
    plt.figure():plot({1,2},{2,3},{ markeredgelinestyles = { "dashed" } })
  end)
end)

test("2-D scatter markers accept dashed outlines and per-point styles", function()
  local fig = plt.figure()
  fig:scatter({ 1, 2, 3 }, { 2, 3, 2 }, {
    marker = "square", edgecolor = "#000000",
    edgelinestyle = "dotted",
    edgelinestyles = { "dashed", "dotted", "solid" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="point"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="point"[^>]*stroke%-dasharray="2 3"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.edgelinestyle, "dotted")
  assert_equal(style.edgelinestyles[1], "dashed")

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_scatter({ 0, 1 }, { 2, 3 }, {
    marker = "square", edgecolor = "#000000",
    edgelinestyle = "dashed",
    edgelinestyles = { "dotted", "dashed" },
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="point"[^>]*stroke%-dasharray="2 3"')
  assert_match(psvg, 'class="point"[^>]*stroke%-dasharray="6 4"')
  local pstyle = polar:to_scene().polar.series[1].style
  assert_equal(pstyle.edgelinestyle, "dashed")
  assert_equal(pstyle.edgelinestyles[1], "dotted")
  assert_error("must be solid, dashed, dotted, or none", function()
    plt.figure():scatter({1},{1},{ edgelinestyle = "bad" })
  end)
  assert_error("must match the number of points", function()
    plt.figure():scatter({1,2},{1,2},{ edgelinestyles = { "dashed" } })
  end)
end)

test("2-D errorbar markers accept dashed outlines and per-point styles", function()
  local fig = plt.figure()
  fig:errorbar({ 1, 2, 3 }, { 2, 3, 2 }, { 0.2, 0.3, 0.2 }, {
    marker = "square", markeredgecolor = "#000000",
    markeredgelinestyle = "dashed",
    markeredgelinestyles = { "dashed", "dotted", "none" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="marker"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="marker"[^>]*stroke%-dasharray="2 3"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.markeredgelinestyle, "dashed")
  assert_equal(style.markeredgelinestyles[2], "dotted")

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_errorbar({ 0, 1 }, { 2, 3 }, { 0.2, 0.3 }, {
    marker = "square", markeredgecolor = "#000000",
    markeredgelinestyle = "dotted",
    markeredgelinestyles = { "dashed", "dotted" },
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="marker"[^>]*stroke%-dasharray="6 4"')
  assert_match(psvg, 'class="marker"[^>]*stroke%-dasharray="2 3"')
  local pstyle = polar:to_scene().polar.series[1].style
  assert_equal(pstyle.markeredgelinestyle, "dotted")
  assert_equal(pstyle.markeredgelinestyles[1], "dashed")
  assert_error("must be solid, dashed, dotted, or none", function()
    plt.figure():errorbar({1},{1},{0.1},{ markeredgelinestyle = "bad" })
  end)
  assert_error("must match the number of points", function()
    plt.figure():errorbar({1,2},{1,2},{0.1,0.1},{ markeredgelinestyles = { "dashed" } })
  end)
end)
