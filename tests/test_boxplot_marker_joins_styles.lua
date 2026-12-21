local plt = require("luaplotlib")

test("boxplot fliers accept edge joins and outline styles", function()
  local fig = plt.figure()
  fig:boxplot({ { 1, 2, 3, 4, 100 }, { 1, 2, 3, 4, 120 } }, {
    flier_edgecolor = "#000000",
    flier_edgejoin = "round",
    flier_edgejoins = { "round", "bevel" },
    flier_edgelinestyle = "dashed",
    flier_edgelinestyles = { "dashed", "dotted" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="box%-outlier"[^>]*stroke%-linejoin="round"')
  assert_match(svg, 'class="box%-outlier"[^>]*stroke%-linejoin="bevel"')
  assert_match(svg, 'class="box%-outlier"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="box%-outlier"[^>]*stroke%-dasharray="2 3"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].flier_edgejoin, "round")
  assert_equal(scene.series[2].flier_edgejoin, "bevel")
  assert_equal(scene.series[1].flier_edgelinestyle, "dashed")
  assert_equal(scene.series[2].flier_edgelinestyle, "dotted")
  assert_error("must be miter, round, or bevel", function()
    plt.figure():boxplot({ { 1, 2, 3, 100 } }, { flier_edgejoin = "bad" })
  end)
  assert_error("must be solid, dashed, dotted, or none", function()
    plt.figure():boxplot({ { 1, 2, 3, 100 } }, { flier_edgelinestyle = "bad" })
  end)
  assert_error("must match the number of samples", function()
    plt.figure():boxplot({ { 1, 2, 3, 100 }, { 1, 2, 3, 120 } },
      { flier_edgejoins = { "round" } })
  end)
end)

test("boxplot mean markers accept edge joins", function()
  local fig = plt.figure()
  fig:boxplot({ { 1, 2, 3, 4 }, { 2, 3, 4, 5 } }, {
    showmeans = true, meanmarker = "square",
    meanmarkeredgecolors = { "#000000", "#000000" },
    meanmarkeredgejoin = "round",
    meanmarkeredgejoins = { "round", "bevel" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="box%-mean%-marker"[^>]*stroke%-linejoin="round"')
  assert_match(svg, 'class="box%-mean%-marker"[^>]*stroke%-linejoin="bevel"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.meanmarkeredgejoin, "round")
  assert_equal(scene.series[2].style.meanmarkeredgejoin, "bevel")
  assert_error("must be miter, round, or bevel", function()
    plt.figure():boxplot({ { 1, 2, 3 } }, { meanmarkeredgejoin = "bad" })
  end)
  assert_error("must have one entry per sample", function()
    plt.figure():boxplot({ { 1, 2, 3 }, { 1, 2, 3 } },
      { meanmarkeredgejoins = { "round" } })
  end)
end)
