local plt = require("luaplotlib")

test("cartesian and polar scatter accept fill/edge alpha arrays", function()
  local fig = plt.figure()
  fig:scatter({ 1, 2 }, { 2, 3 }, {
    alpha = 0.9, edgecolor = "#000000", linewidth = 2,
    edgealpha = 0.4, edgealphas = { 0.2, 0.6 },
    fillalpha = 0.5, fillalphas = { 0.3, 0.7 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="point"[^>]*fill%-opacity="0.3"')
  assert_match(svg, 'class="point"[^>]*fill%-opacity="0.7"')
  assert_match(svg, 'class="point"[^>]*stroke%-opacity="0.2"')
  assert_match(svg, 'class="point"[^>]*stroke%-opacity="0.6"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.edgealpha, 0.4)
  assert_equal(style.edgealphas[2], 0.6)
  assert_equal(style.fillalpha, 0.5)
  assert_equal(style.fillalphas[2], 0.7)
  assert_error("must be <= 1", function()
    plt.figure():scatter({1},{1},{ edgealpha = 2 })
  end)
  assert_error("must be <= 1", function()
    plt.figure():scatter({1},{1},{ fillalpha = 2 })
  end)
  assert_error("must match the number of points", function()
    plt.figure():scatter({1,2},{1,2},{ edgealphas = { 0.5 } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():scatter({1,2},{1,2},{ fillalphas = { 0.5 } })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_scatter({ 0, 1 }, { 2, 3 }, {
    alpha = 0.9, edgecolor = "#000000", linewidth = 2,
    edgealpha = 0.4, edgealphas = { 0.2, 0.6 },
    fillalpha = 0.5, fillalphas = { 0.3, 0.7 },
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="point"[^>]*fill%-opacity="0.3"')
  assert_match(psvg, 'class="point"[^>]*fill%-opacity="0.7"')
  assert_match(psvg, 'class="point"[^>]*stroke%-opacity="0.2"')
  assert_match(psvg, 'class="point"[^>]*stroke%-opacity="0.6"')
  local pstyle = polar:to_scene().polar.series[1].style
  assert_equal(pstyle.edgealpha, 0.4)
  assert_equal(pstyle.edgealphas[2], 0.6)
  assert_equal(pstyle.fillalpha, 0.5)
  assert_equal(pstyle.fillalphas[2], 0.7)
  assert_error("must be <= 1", function()
    plt.figure():polar_scatter({0},{1},{ edgealpha = 2 })
  end)
  assert_error("must be <= 1", function()
    plt.figure():polar_scatter({0},{1},{ fillalpha = 2 })
  end)
  assert_error("must match the number of points", function()
    plt.figure():polar_scatter({0,1},{1,2},{ fillalphas = { 0.5 } })
  end)
end)
