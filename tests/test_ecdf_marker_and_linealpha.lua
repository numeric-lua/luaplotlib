local plt = require("luaplotlib")

test("ecdf accepts independent line alpha and marker outline styles", function()
  local fig = plt.figure()
  fig:ecdf({ 1, 2, 3, 4 }, {
    alpha = 0.8, linealpha = 0.4,
    marker = "square", markeredgecolor = "#000000",
    markeredgejoin = "miter",
    markeredgejoins = { "round", "bevel", "round", "bevel" },
    markeredgelinestyle = "dashed",
    markeredgelinestyles = { "dashed", "dotted", "dashed", "dotted" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="line"[^>]*stroke%-opacity="0.4"')
  assert_match(svg, 'class="marker"[^>]*fill%-opacity="0.8"')
  assert_match(svg, 'class="marker"[^>]*stroke%-linejoin="round"')
  assert_match(svg, 'class="marker"[^>]*stroke%-linejoin="bevel"')
  assert_match(svg, 'class="marker"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="marker"[^>]*stroke%-dasharray="2 3"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.linealpha, 0.4)
  assert_equal(style.markeredgejoin, "miter")
  assert_equal(style.markeredgejoins[2], "bevel")
  assert_equal(style.markeredgelinestyle, "dashed")
  assert_equal(style.markeredgelinestyles[2], "dotted")
  assert_error("must be <= 1", function()
    plt.figure():ecdf({1,2},{ linealpha = 2 })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure():ecdf({1,2},{ markeredgejoin = "bad" })
  end)
  assert_error("must be solid, dashed, dotted, or none", function()
    plt.figure():ecdf({1,2},{ markeredgelinestyle = "bad" })
  end)
  assert_error("must match the number of points", function()
    plt.figure():ecdf({1,2},{ markeredgejoins = { "round" } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():ecdf({1,2},{ markeredgelinestyles = { "dashed" } })
  end)
end)
