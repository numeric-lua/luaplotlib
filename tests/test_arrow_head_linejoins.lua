local plt = require("luaplotlib")

test("quiver arrowheads accept scalar and per-vector line joins", function()
  local fig = plt.figure()
  fig:quiver({ 1, 2 }, { 1, 1 }, { 0.5, 1 }, { 0.2, -0.3 }, {
    headedgecolor = "#000000", headedgewidth = 1,
    headlinejoin = "round",
    headlinejoins = { "round", "bevel" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="quiver%-head"[^>]*stroke%-linejoin="round"')
  assert_match(svg, 'class="quiver%-head"[^>]*stroke%-linejoin="bevel"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.headlinejoin, "round")
  assert_equal(style.headlinejoins[2], "bevel")
  assert_error("must be miter, round, or bevel", function()
    plt.figure():quiver({1},{1},{1},{1},{ headlinejoin = "bad" })
  end)
  assert_error("must match the number of vectors", function()
    plt.figure():quiver({1,2},{1,1},{1,1},{1,1},{ headlinejoins = { "round" } })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure():quiver({1,2},{1,1},{1,1},{1,1},{ headlinejoins = { "round", "bad" } })
  end)
end)

test("polar quiver arrowheads accept scalar and per-vector line joins", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_quiver({ 0, 1 }, { 1, 2 }, { 0.5, 1 }, { 0.2, -0.3 }, {
    headedgecolor = "#000000", headedgewidth = 1,
    headlinejoin = "round",
    headlinejoins = { "bevel", "round" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-quiver%-head"[^>]*stroke%-linejoin="bevel"')
  assert_match(svg, 'class="polar%-quiver%-head"[^>]*stroke%-linejoin="round"')
  local style = fig:to_scene().polar.series[1].style
  assert_equal(style.headlinejoin, "round")
  assert_equal(style.headlinejoins[1], "bevel")
  assert_error("must match the number of vectors", function()
    plt.figure():polar_quiver({0,1},{1,1},{1,1},{1,1},{ headlinejoins = { "round" } })
  end)
end)

test("annotation arrowheads accept line joins", function()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 2, 3 })
  fig:annotate("peak", 1.5, 2.5, {
    arrow = {
      color = "#ff0000", headedgecolor = "#000000", headedgewidth = 1,
      headlinejoin = "bevel",
    },
  })
  assert_match(fig:to_svg(), 'class="annotation%-arrow%-head"[^>]*stroke%-linejoin="bevel"')
  assert_equal(fig:to_scene().annotations[1].arrow.headlinejoin, "bevel")

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar({ 0, 1 }, { 2, 3 })
  polar:annotate("peak", 0.5, 2.2, {
    arrow = {
      color = "#ff0000", headedgecolor = "#000000", headedgewidth = 1,
      headlinejoin = "round",
    },
  })
  assert_match(polar:to_svg(), 'class="annotation%-arrow%-head"[^>]*stroke%-linejoin="round"')
  assert_error("must be miter, round, or bevel", function()
    local f = plt.figure(); f:annotate("n", 1, 2, { arrow = { headlinejoin = "bad" } })
  end)
end)
