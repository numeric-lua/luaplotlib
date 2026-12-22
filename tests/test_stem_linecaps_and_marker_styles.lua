local plt = require("luaplotlib")

test("stem lines accept cap styles", function()
  local fig = plt.figure()
  fig:stem({ 1, 2, 3 }, { 2, 4, 3 }, { capstyle = "round" })
  assert_match(fig:to_svg(), 'class="stem%-line"[^>]*stroke%-linecap="round"')
  assert_equal(fig:to_scene().series[1].style.capstyle, "round")
  assert_error("must be round, butt, or square", function()
    plt.figure():stem({1,2},{1,2},{ capstyle = "bad" })
  end)
end)

test("stem markers accept edge joins and outline styles", function()
  local fig = plt.figure()
  fig:stem({ 1, 2, 3 }, { 2, 4, 3 }, {
    marker = "square", markeredgecolor = "#000000",
    markeredgejoin = "round",
    markeredgejoins = { "round", "bevel", "round" },
    markeredgelinestyle = "dashed",
    markeredgelinestyles = { "dashed", "dotted", "none" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="stem%-marker"[^>]*stroke%-linejoin="round"')
  assert_match(svg, 'class="stem%-marker"[^>]*stroke%-linejoin="bevel"')
  assert_match(svg, 'class="stem%-marker"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="stem%-marker"[^>]*stroke%-dasharray="2 3"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.markeredgejoin, "round")
  assert_equal(style.markeredgejoins[2], "bevel")
  assert_equal(style.markeredgelinestyle, "dashed")
  assert_equal(style.markeredgelinestyles[2], "dotted")
  assert_error("must be miter, round, or bevel", function()
    plt.figure():stem({1,2},{1,2},{ markeredgejoin = "bad" })
  end)
  assert_error("must be solid, dashed, dotted, or none", function()
    plt.figure():stem({1,2},{1,2},{ markeredgelinestyle = "bad" })
  end)
  assert_error("must match the number of points", function()
    plt.figure():stem({1,2},{1,2},{ markeredgejoins = { "round" } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():stem({1,2},{1,2},{ markeredgelinestyles = { "dashed" } })
  end)
end)
