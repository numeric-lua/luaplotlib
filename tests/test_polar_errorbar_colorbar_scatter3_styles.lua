local plt = require("luaplotlib")

test("polar errorbar and colorbar accept line cap/join and frame corner", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_errorbar({ 0, 1 }, { 2, 3 }, { 0.2, 0.3 }, {
    marker = "circle", linecap = "square", linejoin = "bevel",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-errorbar%-line"[^>]*stroke%-linecap="square" stroke%-linejoin="bevel"')
  assert_match(svg, 'class="polar%-errorbar polar%-errorbar%-r"[^>]*stroke%-linejoin="bevel"')
  local style = fig:to_scene().polar.series[1].style
  assert_equal(style.linecap, "square")
  assert_equal(style.linejoin, "bevel")
  assert_error("must be round, butt, or square", function()
    plt.figure():polar_errorbar({0},{1},{0.1},{ linecap = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure():polar_errorbar({0},{1},{0.1},{ linejoin = "bad" })
  end)

  local heat = plt.figure()
  heat:imshow({ { 1, 2 }, { 3, 4 } },
    { colorbar = true, colorbar_label = "value" })
  heat:colorbar_style({ framecorner = 5 })
  local hsvg = heat:to_svg()
  assert_match(hsvg, 'class="colorbar%-frame"[^>]*rx="5"')
  assert_equal(heat:to_scene().colorbar_style.framecorner, 5)
  assert_error("must be >= 0", function()
    plt.figure():colorbar_style({ framecorner = -1 })
  end)
end)

test("scatter3 accepts marker fill alpha aliases", function()
  local fig = plt.figure3d({ width = 480, height = 360 })
  fig:scatter({ 1, 2 }, { 1, 2 }, { 1, 2 }, {
    marker = "circle", color = "#ff0000",
    markerfillalpha = 0.4,
    markerfillalphas = { 0.3, 0.7 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="scatter3d%-marker"[^>]*fill%-opacity="0.3"')
  assert_match(svg, 'class="scatter3d%-marker"[^>]*fill%-opacity="0.7"')
  local series = fig:to_scene().series[1]
  assert_equal(series.fillalpha, 0.3)
  assert_equal(series.fillalphas[2], 0.7)
  assert_error("must have one entry per point", function()
    plt.figure3d():scatter({1,2},{1,2},{1,2},{ markerfillalphas = { 0.5 } })
  end)
  assert_error("must be <= 1", function()
    plt.figure3d():scatter({1,2},{1,2},{1,2},{ markerfillalpha = 2 })
  end)
end)
