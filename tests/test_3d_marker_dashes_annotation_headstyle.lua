local plt = require("luaplotlib")

test("figure3d scatter accepts dashed marker outlines", function()
  local fig = plt.figure3d()
  fig:scatter({ 0, 1 }, { 0, 1 }, { 0, 1 }, {
    edgecolor = "#000000", edgelinestyle = "dashed",
  })
  assert_match(fig:to_svg(), 'class="scatter3d%-marker"[^>]*stroke%-dasharray="6 4"')
  assert_equal(fig:to_scene().series[1].edgelinestyle, "dashed")
  assert_error("must be solid, dashed, dotted, or none", function()
    plt.figure3d():scatter({0},{0},{0},{ edgelinestyle = "bad" })
  end)

  local array_fig = plt.figure3d()
  array_fig:scatter({ 0, 1, 2 }, { 0, 1, 2 }, { 0, 1, 2 }, {
    edgecolor = "#000000",
    edgelinestyles = { "dashed", "dotted", "none" },
  })
  local svg = array_fig:to_svg()
  assert_match(svg, 'class="scatter3d%-marker"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="scatter3d%-marker"[^>]*stroke%-dasharray="2 3"')
  assert_equal(array_fig:to_scene().series[1].edgelinestyles[2], "dotted")
  assert_error("must have one entry per point", function()
    plt.figure3d():scatter({0,1},{0,1},{0,1},{ edgelinestyles = { "dashed" } })
  end)
  assert_error("must be solid, dashed, dotted, or none", function()
    plt.figure3d():scatter({0,1},{0,1},{0,1},{ edgelinestyles = { "dashed", "bad" } })
  end)
end)

test("figure3d plot markers accept dashed outlines", function()
  local fig = plt.figure3d()
  fig:plot({ 0, 1 }, { 0, 1 }, { 0, 1 }, {
    marker = "square", markeredgecolor = "#000000",
    markeredgelinestyle = "dotted",
    markeredgelinestyles = { "dotted", "dashed" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="line3d%-marker"[^>]*stroke%-dasharray="2 3"')
  assert_match(svg, 'class="line3d%-marker"[^>]*stroke%-dasharray="6 4"')
  local style = fig:to_scene().series[1]
  assert_equal(style.markeredgelinestyle, "dotted")
  assert_equal(style.markeredgelinestyles[2], "dashed")
  assert_error("must be solid, dashed, dotted, or none", function()
    plt.figure3d():plot({0},{0},{0},{ markeredgelinestyle = "bad" })
  end)
  assert_error("must have one entry per point", function()
    plt.figure3d():plot({0,1},{0,1},{0,1},{ markeredgelinestyles = { "dotted" } })
  end)
end)

test("annotation arrowheads accept outline line styles", function()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 2, 3 })
  fig:annotate("peak", 1.5, 2.5, {
    arrow = {
      color = "#ff0000", headedgecolor = "#000000", headedgewidth = 1,
      headlinestyle = "dashed",
    },
  })
  assert_match(fig:to_svg(), 'class="annotation%-arrow%-head"[^>]*stroke%-dasharray="6 4"')
  assert_equal(fig:to_scene().annotations[1].arrow.headlinestyle, "dashed")

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar({ 0, 1 }, { 2, 3 })
  polar:annotate("peak", 0.5, 2.2, {
    arrow = {
      color = "#ff0000", headedgecolor = "#000000", headedgewidth = 1,
      headlinestyle = "dotted",
    },
  })
  assert_match(polar:to_svg(), 'class="annotation%-arrow%-head"[^>]*stroke%-dasharray="2 3"')
  assert_error("must be solid, dashed, dotted, or none", function()
    local f = plt.figure(); f:annotate("n", 1, 2, { arrow = { headlinestyle = "bad" } })
  end)
end)
