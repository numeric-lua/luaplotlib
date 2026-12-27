local plt = require("luaplotlib")

test("ecdf honors scalar marker face/edge styles and joins", function()
  local fig = plt.figure()
  fig:ecdf({ 1, 2, 3, 4 }, {
    marker = "square", alpha = 0.9,
    markerfacecolor = "#ffffff",
    markeredgecolor = "#ff0000",
    markeredgewidth = 2,
    markeredgejoin = "round",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="marker"[^>]*fill="#ffffff"[^>]*stroke="#ff0000" stroke%-width="2"[^>]*stroke%-linejoin="round"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.markerfacecolor, "#ffffff")
  assert_equal(style.markeredgecolor, "#ff0000")
  assert_equal(style.markeredgewidth, 2)
  assert_equal(style.markeredgejoin, "round")
  assert_error("must be >= 0", function()
    plt.figure():ecdf({1,2},{ markeredgewidth = -1 })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure():ecdf({1,2},{ markeredgejoin = "bad" })
  end)
end)

test("ecdf accepts per-point marker face colors", function()
  local fig = plt.figure()
  fig:ecdf({ 1, 2, 3 }, {
    marker = "circle",
    markerfacecolors = { "#ff0000", "#00ff00", "#0000ff" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="marker"[^>]*fill="#ff0000"')
  assert_match(svg, 'class="marker"[^>]*fill="#0000ff"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.markerfacecolors[3], "#0000ff")
  assert_error("must match the number of points", function()
    plt.figure():ecdf({1,2},{ markerfacecolors = { "#fff" } })
  end)

  local table_fig = plt.figure()
  table_fig:ecdf({ 1, 2 }, {
    marker = "circle", markerfacecolor = { "#ffffff", "#000000" },
  })
  assert_match(table_fig:to_svg(), 'class="marker"[^>]*fill="#000000"')
  assert_equal(table_fig:to_scene().series[1].style.markerfacecolors[2],
    "#000000")
  assert_error("must match the number of points", function()
    plt.figure():ecdf({1,2},{ markerfacecolor = { "#fff" } })
  end)

  local alias_fig = plt.figure()
  alias_fig:ecdf({ 1, 2 }, {
    marker = "circle",
    markeredgecolor = { "#ff0000", "#00ff00" },
    markeredgewidth = { 1, 2 },
    markersize = { 3, 5 },
  })
  local alias_svg = alias_fig:to_svg()
  assert_match(alias_svg, 'class="marker"[^>]*r="3"[^>]*stroke="#ff0000" stroke%-width="1"')
  assert_match(alias_svg, 'class="marker"[^>]*r="5"[^>]*stroke="#00ff00" stroke%-width="2"')
  local alias_style = alias_fig:to_scene().series[1].style
  assert_equal(alias_style.markeredgecolors[2], "#00ff00")
  assert_equal(alias_style.markeredgewidths[2], 2)
  assert_equal(alias_style.markersizes[2], 5)
  assert_error("must match the number of points", function()
    plt.figure():ecdf({1,2},{ markeredgecolor = { "#fff" } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():ecdf({1,2},{ markeredgewidth = { 1 } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():ecdf({1,2},{ markersize = { 3 } })
  end)
end)
