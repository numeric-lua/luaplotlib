local plt = require("luaplotlib")

test("plot marker face/edge colors and widths accept per-point arrays", function()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 2, 3 }, {
    marker = "circle",
    markerfacecolor = { "#ffffff", "#000000" },
    markeredgecolor = { "#ff0000", "#00ff00" },
    markeredgewidth = { 1, 2 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="marker"[^>]*fill="#ffffff"')
  assert_match(svg, 'class="marker"[^>]*fill="#000000"')
  assert_match(svg, 'class="marker"[^>]*stroke="#ff0000" stroke%-width="1"')
  assert_match(svg, 'class="marker"[^>]*stroke="#00ff00" stroke%-width="2"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.markerfacecolors[2], "#000000")
  assert_equal(style.markeredgecolors[2], "#00ff00")
  assert_equal(style.markeredgewidths[2], 2)
  assert_error("must match the number of points", function()
    plt.figure():plot({1,2},{1,2},{ markerfacecolor = { "#fff" } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():plot({1,2},{1,2},{ markeredgecolor = { "#fff" } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():plot({1,2},{1,2},{ markeredgewidth = { 1 } })
  end)
  assert_error("must be >= 0", function()
    plt.figure():plot({1,2},{1,2},{ markeredgewidth = { 1, -1 } })
  end)
end)

test("plot accepts plural marker color and width arrays", function()
  local fig = plt.figure()
  fig:plot({ 1, 2, 3 }, { 2, 3, 4 }, {
    marker = "square",
    markerfacecolors = { "#ff0000", "#00ff00", "#0000ff" },
    markeredgecolors = { "#111111", "#222222", "#333333" },
    markeredgewidths = { 1, 2, 3 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="marker"[^>]*fill="#ff0000"')
  assert_match(svg, 'class="marker"[^>]*fill="#0000ff"')
  assert_match(svg, 'class="marker"[^>]*stroke="#333333" stroke%-width="3"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.markerfacecolors[3], "#0000ff")
  assert_equal(style.markeredgecolors[2], "#222222")
  assert_equal(style.markeredgewidths[3], 3)
  assert_error("must match the number of points", function()
    plt.figure():plot({1,2},{1,2},{ markerfacecolors = { "#fff" } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():plot({1,2},{1,2},{ markeredgecolors = { "#fff" } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():plot({1,2},{1,2},{ markeredgewidths = { 1 } })
  end)
end)
