local plt = require("luaplotlib")

test("figure3d scatter accepts marker edge joins", function()
  local fig = plt.figure3d()
  fig:scatter({ 0, 1 }, { 0, 1 }, { 0, 1 }, {
    edgecolor = "#000000", edgewidth = 1, edgejoin = "round",
  })
  assert_match(fig:to_svg(), 'class="scatter3d%-marker"[^>]*stroke%-linejoin="round"')
  assert_equal(fig:to_scene().series[1].edgejoin, "round")
  assert_error("must be miter, round, or bevel", function()
    plt.figure3d():scatter({0},{0},{0},{ edgejoin = "bad" })
  end)

  local array_fig = plt.figure3d()
  array_fig:scatter({ 0, 1 }, { 0, 1 }, { 0, 1 }, {
    edgecolor = "#000000", edgejoins = { "round", "bevel" },
  })
  local svg = array_fig:to_svg()
  assert_match(svg, 'class="scatter3d%-marker"[^>]*stroke%-linejoin="round"')
  assert_match(svg, 'class="scatter3d%-marker"[^>]*stroke%-linejoin="bevel"')
  assert_equal(array_fig:to_scene().series[1].edgejoins[2], "bevel")
  assert_error("must have one entry per point", function()
    plt.figure3d():scatter({0,1},{0,1},{0,1},{ edgejoins = { "round" } })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure3d():scatter({0,1},{0,1},{0,1},{ edgejoins = { "round", "bad" } })
  end)
end)

test("figure3d plot markers accept edge joins", function()
  local fig = plt.figure3d()
  fig:plot({ 0, 1 }, { 0, 1 }, { 0, 1 }, {
    marker = "square", markeredgecolor = "#000000",
    markeredgejoin = "bevel",
    markeredgejoins = { "bevel", "round" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="line3d%-marker"[^>]*stroke%-linejoin="bevel"')
  assert_match(svg, 'class="line3d%-marker"[^>]*stroke%-linejoin="round"')
  local style = fig:to_scene().series[1]
  assert_equal(style.markeredgejoin, "bevel")
  assert_equal(style.markeredgejoins[2], "round")
  assert_error("must be miter, round, or bevel", function()
    plt.figure3d():plot({0},{0},{0},{ markeredgejoin = "bad" })
  end)
  assert_error("must have one entry per point", function()
    plt.figure3d():plot({0,1},{0,1},{0,1},{ markeredgejoins = { "round" } })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure3d():plot({0,1},{0,1},{0,1},{ markeredgejoins = { "round", "bad" } })
  end)
end)

test("legend handles accept per-entry outline joins", function()
  local fig = plt.figure()
  fig:bar({ "a" }, { 2 }, { label = "one" })
  fig:bar({ "b" }, { 3 }, { label = "two" })
  fig:legend({
    handleedgecolor = "#000000", handleedgewidth = 1,
    handleedgejoin = "miter",
    handleedgejoins = { "round", "bevel" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'rx="1"[^>]*stroke%-linejoin="round"')
  assert_match(svg, 'rx="1"[^>]*stroke%-linejoin="bevel"')
  local style = fig:to_scene().legend_style
  assert_equal(style.handleedgejoin, "miter")
  assert_equal(style.handleedgejoins[2], "bevel")
  assert_error("must have one entry per label", function()
    local f = plt.figure(); f:plot({1,2},{2,3},{label="l"})
    f:legend({ handleedgejoins = { "round", "bevel" } })
  end)
  assert_error("must be miter, round, or bevel", function()
    local f = plt.figure(); f:plot({1,2},{2,3},{label="l"})
    f:legend({ handleedgejoins = { "bad" } })
  end)
end)
