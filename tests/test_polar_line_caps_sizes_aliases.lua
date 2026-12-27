local plt = require("luaplotlib")

test("polar line accepts line caps/joins and marker size aliases", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar({ 0, 1, 2 }, { 2, 3, 4 }, {
    marker = "square", linewidth = 2,
    linecap = "butt", linejoin = "bevel",
    markersizes = { 3, 5, 7 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-line"[^>]*stroke%-linecap="butt" stroke%-linejoin="bevel"')
  assert_match(svg, 'class="marker"[^>]*width="6"')
  assert_match(svg, 'class="marker"[^>]*width="14"')
  local style = fig:to_scene().polar.series[1].style
  assert_equal(style.linecap, "butt")
  assert_equal(style.linejoin, "bevel")
  assert_equal(style.markersizes[2], 5)
  assert_error("must be round, butt, or square", function()
    plt.figure():polar({0,1},{1,2},{ linecap = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure():polar({0,1},{1,2},{ linejoin = "bad" })
  end)
  assert_error("must match the number of points", function()
    plt.figure():polar({0,1},{1,2},{ markersizes = { 3 } })
  end)

  local size_fig = plt.figure({ width = 480, height = 480 })
  size_fig:polar({ 0, 1 }, { 2, 3 }, {
    marker = "circle", size = { 4, 6 },
  })
  assert_match(size_fig:to_svg(), 'class="marker"[^>]*r="4"')
  assert_match(size_fig:to_svg(), 'class="marker"[^>]*r="6"')
  assert_equal(size_fig:to_scene().polar.series[1].style.markersizes[2], 6)
  assert_error("must match the number of points", function()
    plt.figure():polar({0,1},{1,2},{ marker = "circle", size = { 4 } })
  end)

  local s_fig = plt.figure({ width = 480, height = 480 })
  s_fig:polar({ 0, 1 }, { 2, 3 }, {
    marker = "circle", s = { 3, 5 },
  })
  assert_match(s_fig:to_svg(), 'class="marker"[^>]*r="3"')
  assert_match(s_fig:to_svg(), 'class="marker"[^>]*r="5"')
  assert_equal(s_fig:to_scene().polar.series[1].style.markersizes[2], 5)
  assert_error("must match the number of points", function()
    plt.figure():polar({0,1},{1,2},{ marker = "circle", s = { 3 } })
  end)
end)
