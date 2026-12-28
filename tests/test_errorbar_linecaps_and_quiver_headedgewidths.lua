local plt = require("luaplotlib")

test("errorbar line caps/joins and polar_errorbar markersizes", function()
  local err = plt.figure()
  err:errorbar({ 1, 2 }, { 2, 3 }, { 0.2, 0.3 }, {
    linecap = "square", linejoin = "bevel",
  })
  local esvg = err:to_svg()
  assert_match(esvg, 'class="line"[^>]*stroke%-linecap="square" stroke%-linejoin="bevel"')
  local style = err:to_scene().series[1].style
  assert_equal(style.linecap, "square")
  assert_equal(style.linejoin, "bevel")
  assert_error("must be round, butt, or square", function()
    plt.figure():errorbar({1},{1},{0.1},{ linecap = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure():errorbar({1},{1},{0.1},{ linejoin = "bad" })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_errorbar({ 0, 1 }, { 2, 3 }, { 0.2, 0.3 }, {
    markersizes = { 3, 5 },
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="marker"[^>]*r="3"')
  assert_match(psvg, 'class="marker"[^>]*r="5"')
  assert_equal(polar:to_scene().polar.series[1].style.markersizes[2], 5)
  assert_error("must match the number of points", function()
    plt.figure():polar_errorbar({0,1},{1,2},{0.1,0.1},{ markersizes = { 3 } })
  end)
end)

test("quiver and polar_quiver accept plural headedgewidths", function()
  local quiver = plt.figure()
  quiver:quiver({ 0, 1 }, { 0, 1 }, { 1, 1 }, { 1, -1 }, {
    headedgecolors = { "#111111", "#222222" },
    headedgewidths = { 1, 3 },
    headcolor = "#ff0000",
  })
  local qsvg = quiver:to_svg()
  assert_match(qsvg, 'class="quiver%-head"[^>]*stroke="#111111" stroke%-width="1"')
  assert_match(qsvg, 'class="quiver%-head"[^>]*stroke="#222222" stroke%-width="3"')
  local qstyle = quiver:to_scene().series[1].style
  assert_equal(qstyle.headedgewidths[2], 3)
  assert_error("must match the number of vectors", function()
    plt.figure():quiver({0,1},{0,1},{1,1},{1,1},{ headedgewidths = { 1 } })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_quiver({ 0, 1 }, { 2, 3 }, { 1, 0 }, { 0, 1 }, {
    headedgecolors = { "#111111", "#222222" },
    headedgewidths = { 1, 3 },
    headcolor = "#ff0000",
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="polar%-quiver%-head"[^>]*stroke="#111111" stroke%-width="1"')
  assert_match(psvg, 'class="polar%-quiver%-head"[^>]*stroke="#222222" stroke%-width="3"')
  local pstyle = polar:to_scene().polar.series[1].style
  assert_equal(pstyle.headedgewidths[2], 3)
  assert_error("must match the number of vectors", function()
    plt.figure():polar_quiver({0,1},{1,2},{1,1},{1,1},
      { headedgewidths = { 1 } })
  end)
end)
