local plt = require("luaplotlib")

test("imshow cell outlines accept colors, widths, alpha, dash, and joins", function()
  local fig = plt.figure()
  fig:imshow({ { 1, 2 }, { 3, 4 } }, {
    edgecolor = "#000000", linewidth = 2, edgealpha = 0.5,
    linestyle = "dashed", linejoin = "bevel",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="heatmap%-cell"[^>]*stroke="#000000" stroke%-width="2" stroke%-opacity="0.5" stroke%-dasharray="6 4" stroke%-linejoin="bevel"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.edgecolor, "#000000")
  assert_equal(style.linewidth, 2)
  assert_equal(style.edgealpha, 0.5)
  assert_equal(style.linestyle, "dashed")
  assert_equal(style.linejoin, "bevel")
  assert_error("must be >= 0", function()
    plt.figure():imshow({ { 1 } }, { linewidth = -1 })
  end)
  assert_error("must be <= 1", function()
    plt.figure():imshow({ { 1 } }, { edgealpha = 2 })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    plt.figure():imshow({ { 1 } }, { linestyle = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure():imshow({ { 1 } }, { linejoin = "bad" })
  end)
end)
