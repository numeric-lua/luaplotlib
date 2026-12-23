local plt = require("luaplotlib")

test("plot and polar lines accept independent line alpha", function()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 2, 3 }, {
    marker = "circle", alpha = 0.8, linealpha = 0.4,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="line"[^>]*stroke%-opacity="0.4"')
  assert_match(svg, 'class="marker"[^>]*fill%-opacity="0.8"')
  assert_equal(fig:to_scene().series[1].style.linealpha, 0.4)
  assert_error("must be <= 1", function()
    plt.figure():plot({1,2},{1,2},{ linealpha = 2 })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar({ 0, 1 }, { 2, 3 }, {
    marker = "circle", alpha = 0.8, linealpha = 0.4,
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="polar%-line"[^>]*stroke%-opacity="0.4"')
  assert_match(psvg, 'class="marker"[^>]*fill%-opacity="0.8"')
  assert_equal(polar:to_scene().polar.series[1].style.linealpha, 0.4)
  assert_error("must be <= 1", function()
    plt.figure():polar({0,1},{1,2},{ linealpha = 2 })
  end)
end)

test("errorbar lines accept independent line alpha", function()
  local fig = plt.figure()
  fig:errorbar({ 1, 2 }, { 2, 3 }, { 0.2, 0.3 }, {
    alpha = 0.8, linealpha = 0.4, erroralpha = 0.9,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="line"[^>]*stroke%-opacity="0.4"')
  assert_match(svg, 'class="marker"[^>]*fill%-opacity="0.8"')
  assert_match(svg, 'class="errorbar"[^>]*stroke%-opacity="0.9"')
  assert_equal(fig:to_scene().series[1].style.linealpha, 0.4)
  assert_error("must be <= 1", function()
    plt.figure():errorbar({1},{1},{0.1},{ linealpha = 2 })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_errorbar({ 0, 1 }, { 2, 3 }, { 0.2, 0.3 }, {
    alpha = 0.8, linealpha = 0.4, erroralpha = 0.9,
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="polar%-errorbar%-line"[^>]*stroke%-opacity="0.4"')
  assert_match(psvg, 'class="marker"[^>]*fill%-opacity="0.8"')
  assert_equal(polar:to_scene().polar.series[1].style.linealpha, 0.4)
  assert_error("must be <= 1", function()
    plt.figure():polar_errorbar({0},{1},{0.1},{ linealpha = 2 })
  end)
end)

test("stem lines accept independent line alpha", function()
  local fig = plt.figure()
  fig:stem({ 1, 2 }, { 2, 3 }, {
    marker = "circle", alpha = 0.8, linealpha = 0.4,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="stem%-line"[^>]*stroke%-opacity="0.4"')
  assert_match(svg, 'class="stem%-marker"[^>]*fill%-opacity="0.8"')
  assert_equal(fig:to_scene().series[1].style.linealpha, 0.4)
  assert_error("must be <= 1", function()
    plt.figure():stem({1},{1},{ linealpha = 2 })
  end)
end)
