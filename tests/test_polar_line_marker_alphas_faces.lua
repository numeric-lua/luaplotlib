local plt = require("luaplotlib")

test("polar line markers accept face colors and independent edge/fill alpha", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar({ 0, 1 }, { 2, 3 }, {
    marker = "circle", alpha = 0.9,
    markerfacecolor = "#ffffff",
    markerfacecolors = { "#ffffff", "#000000" },
    markerfillalpha = 0.4,
    markerfillalphas = { 0.3, 0.7 },
    markeredgecolor = "#ff0000",
    markeredgewidth = 2,
    markeredgealpha = 0.8,
    markeredgealphas = { 0.5, 0.9 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="marker"[^>]*fill="#ffffff" fill%-opacity="0.3"')
  assert_match(svg, 'class="marker"[^>]*fill="#000000" fill%-opacity="0.7"')
  assert_match(svg, 'class="marker"[^>]*stroke="#ff0000" stroke%-width="2" stroke%-opacity="0.5"')
  assert_match(svg, 'class="marker"[^>]*stroke="#ff0000" stroke%-width="2" stroke%-opacity="0.9"')
  local style = fig:to_scene().polar.series[1].style
  assert_equal(style.markerfacecolor, "#ffffff")
  assert_equal(style.markerfacecolors[2], "#000000")
  assert_equal(style.markerfillalpha, 0.4)
  assert_equal(style.markerfillalphas[2], 0.7)
  assert_equal(style.markeredgealpha, 0.8)
  assert_equal(style.markeredgealphas[2], 0.9)
  assert_error("must be <= 1", function()
    plt.figure():polar({0,1},{1,2},{ markerfillalpha = 2 })
  end)
  assert_error("must be <= 1", function()
    plt.figure():polar({0,1},{1,2},{ markeredgealpha = 2 })
  end)
  assert_error("must match the number of points", function()
    plt.figure():polar({0,1},{1,2},{ markerfillalphas = { 0.5 } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():polar({0,1},{1,2},{ markeredgealphas = { 0.5 } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():polar({0,1},{1,2},{ markerfacecolors = { "#ffffff" } })
  end)
end)
