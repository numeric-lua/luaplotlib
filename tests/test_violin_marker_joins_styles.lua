local plt = require("luaplotlib")

test("violin extrema markers accept edge joins and outline styles", function()
  local fig = plt.figure()
  fig:violinplot({ { 1, 2, 3, 4, 5 }, { 2, 3, 4, 5, 6 } }, {
    extremaedgewidth = 1.5,
    extremaedgecolors = { "#000000", "#000000" },
    extremaedgejoin = "round",
    extremaedgejoins = { "round", "bevel" },
    extremaedgelinestyle = "dashed",
    extremaedgelinestyles = { "dashed", "dotted" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="violin%-extrema"[^>]*stroke%-linejoin="round"')
  assert_match(svg, 'class="violin%-extrema"[^>]*stroke%-linejoin="bevel"')
  assert_match(svg, 'class="violin%-extrema"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="violin%-extrema"[^>]*stroke%-dasharray="2 3"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.extremaedgejoin, "round")
  assert_equal(scene.series[2].style.extremaedgejoin, "bevel")
  assert_equal(scene.series[1].style.extremaedgelinestyle, "dashed")
  assert_equal(scene.series[2].style.extremaedgelinestyle, "dotted")
  assert_error("must be miter, round, or bevel", function()
    plt.figure():violinplot({ { 1, 2, 3 } }, { extremaedgejoin = "bad" })
  end)
  assert_error("must be solid, dashed, dotted, or none", function()
    plt.figure():violinplot({ { 1, 2, 3 } }, { extremaedgelinestyle = "bad" })
  end)
  assert_error("must have one entry per sample", function()
    plt.figure():violinplot({ { 1, 2, 3 }, { 1, 2, 3 } },
      { extremaedgejoins = { "round" } })
  end)
end)

test("violin mean markers accept edge joins", function()
  local fig = plt.figure()
  fig:violinplot({ { 1, 2, 3, 4, 5 }, { 2, 3, 4, 5, 6 } }, {
    showmeans = true,
    meanmarkeredgecolors = { "#000000", "#000000" },
    meanmarkeredgejoin = "round",
    meanmarkeredgejoins = { "round", "bevel" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="violin%-mean%-marker"[^>]*stroke%-linejoin="round"')
  assert_match(svg, 'class="violin%-mean%-marker"[^>]*stroke%-linejoin="bevel"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.meanmarkeredgejoin, "round")
  assert_equal(scene.series[2].style.meanmarkeredgejoin, "bevel")
  assert_error("must be miter, round, or bevel", function()
    plt.figure():violinplot({ { 1, 2, 3 } }, { meanmarkeredgejoin = "bad" })
  end)
  assert_error("must have one entry per sample", function()
    plt.figure():violinplot({ { 1, 2, 3 }, { 1, 2, 3 } },
      { meanmarkeredgejoins = { "round" } })
  end)
end)
