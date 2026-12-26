local plt = require("luaplotlib")

test("polar heatmap cells accept outline styles", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_heatmap({ { 1, 2 }, { 3, 4 } }, {
    alpha = 0.8, edgecolor = "#000000", linewidth = 2, edgealpha = 0.5,
    linestyle = "dashed", linejoin = "bevel",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-heatmap%-cell"[^>]*stroke="#000000" stroke%-width="2" stroke%-opacity="0.5" stroke%-dasharray="6 4" stroke%-linejoin="bevel"')
  local hm = fig:to_scene().polar.heatmaps[1]
  assert_equal(hm.edgecolor, "#000000")
  assert_equal(hm.linewidth, 2)
  assert_equal(hm.edgealpha, 0.5)
  assert_equal(hm.linestyle, "dashed")
  assert_equal(hm.linejoin, "bevel")
  assert_error("must be >= 0", function()
    plt.figure():polar_heatmap({ { 1, 2 }, { 3, 4 } }, { linewidth = -1 })
  end)
  assert_error("must be <= 1", function()
    plt.figure():polar_heatmap({ { 1, 2 }, { 3, 4 } }, { edgealpha = 2 })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    plt.figure():polar_heatmap({ { 1, 2 }, { 3, 4 } }, { linestyle = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure():polar_heatmap({ { 1, 2 }, { 3, 4 } }, { linejoin = "bad" })
  end)
end)
