local plt = require("luaplotlib")

test("2-D plot markers accept scalar and per-point line joins", function()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 2, 3 }, {
    marker = "square", markeredgecolor = "#000000",
    markeredgejoin = "round",
    markeredgejoins = { "round", "bevel" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="marker"[^>]*stroke%-linejoin="round"')
  assert_match(svg, 'class="marker"[^>]*stroke%-linejoin="bevel"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.markeredgejoin, "round")
  assert_equal(style.markeredgejoins[2], "bevel")

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar({ 0, 1 }, { 2, 3 }, {
    marker = "square", markeredgecolor = "#000000",
    markeredgejoin = "bevel",
    markeredgejoins = { "round", "bevel" },
  })
  assert_match(polar:to_svg(), 'class="marker"[^>]*stroke%-linejoin="round"')
  local pstyle = polar:to_scene().polar.series[1].style
  assert_equal(pstyle.markeredgejoin, "bevel")
  assert_equal(pstyle.markeredgejoins[2], "bevel")
  assert_error("must be miter, round, or bevel", function()
    plt.figure():plot({1,2},{2,3},{ markeredgejoin = "bad" })
  end)
  assert_error("must match the number of points", function()
    plt.figure():plot({1,2},{2,3},{ markeredgejoins = { "round" } })
  end)
end)

test("2-D scatter markers accept scalar and per-point line joins", function()
  local fig = plt.figure()
  fig:scatter({ 1, 2 }, { 2, 3 }, {
    marker = "square", edgecolor = "#000000",
    edgejoin = "round", edgejoins = { "bevel", "round" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="point"[^>]*stroke%-linejoin="bevel"')
  assert_match(svg, 'class="point"[^>]*stroke%-linejoin="round"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.edgejoin, "round")
  assert_equal(style.edgejoins[1], "bevel")

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_scatter({ 0, 1 }, { 2, 3 }, {
    marker = "square", edgecolor = "#000000",
    edgejoin = "bevel", edgejoins = { "round", "bevel" },
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="point"[^>]*stroke%-linejoin="round"')
  assert_match(psvg, 'class="point"[^>]*stroke%-linejoin="bevel"')
  local pstyle = polar:to_scene().polar.series[1].style
  assert_equal(pstyle.edgejoin, "bevel")
  assert_equal(pstyle.edgejoins[2], "bevel")
  assert_error("must be miter, round, or bevel", function()
    plt.figure():scatter({1},{1},{ edgejoin = "bad" })
  end)
  assert_error("must match the number of points", function()
    plt.figure():scatter({1,2},{1,2},{ edgejoins = { "round" } })
  end)
end)

test("2-D errorbar markers accept scalar and per-point line joins", function()
  local fig = plt.figure()
  fig:errorbar({ 1, 2 }, { 2, 3 }, { 0.2, 0.3 }, {
    marker = "square", markeredgecolor = "#000000",
    markeredgejoin = "round",
    markeredgejoins = { "bevel", "round" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="marker"[^>]*stroke%-linejoin="bevel"')
  assert_match(svg, 'class="marker"[^>]*stroke%-linejoin="round"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.markeredgejoin, "round")
  assert_equal(style.markeredgejoins[1], "bevel")

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_errorbar({ 0, 1 }, { 2, 3 }, { 0.2, 0.3 }, {
    marker = "square", markeredgecolor = "#000000",
    markeredgejoin = "bevel",
    markeredgejoins = { "round", "bevel" },
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="marker"[^>]*stroke%-linejoin="round"')
  assert_match(psvg, 'class="marker"[^>]*stroke%-linejoin="bevel"')
  local pstyle = polar:to_scene().polar.series[1].style
  assert_equal(pstyle.markeredgejoin, "bevel")
  assert_equal(pstyle.markeredgejoins[2], "bevel")
  assert_error("must be miter, round, or bevel", function()
    plt.figure():errorbar({1},{1},{0.1},{ markeredgejoin = "bad" })
  end)
  assert_error("must match the number of points", function()
    plt.figure():errorbar({1,2},{1,2},{0.1,0.1},{ markeredgejoins = { "round" } })
  end)
end)
