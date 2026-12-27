local plt = require("luaplotlib")

test("boxplot flier and violin width aliases accept arrays", function()
  local box = plt.figure()
  box:boxplot({ { 1, 2, 3, 100 }, { 2, 3, 4, 200 } }, {
    flier_markersizes = { 2, 4 },
    flier_edgewidths = { 1, 3 },
  })
  local bsvg = box:to_svg()
  assert_match(bsvg, 'class="box%-outlier"[^>]*r="2"[^>]*stroke%-width="1"')
  assert_match(bsvg, 'class="box%-outlier"[^>]*r="4"[^>]*stroke%-width="3"')
  assert_error("must match the number of samples", function()
    plt.figure():boxplot({ {1,2}, {1,2} }, { flier_markersizes = { 2 } })
  end)
  assert_error("must match the number of samples", function()
    plt.figure():boxplot({ {1,2}, {1,2} }, { flier_edgewidths = { 1 } })
  end)

  local violin = plt.figure()
  violin:violinplot({ { 1, 2, 3 }, { 2, 3, 4 } }, {
    centerwidths = { 1, 3 },
    extremasizes = { 2, 5 },
    extremaedgewidths = { 1.5, 2.5 },
    extremaedgecolors = { "#000000", "#000000" },
    showextrema = true,
  })
  local vsvg = violin:to_svg()
  assert_match(vsvg, 'class="violin%-center"[^>]*stroke%-width="3"')
  assert_match(vsvg, 'class="violin%-extrema"[^>]*stroke%-width="2.5"')
  local scene = violin:to_scene()
  assert_equal(scene.series[2].style.centerwidth, 3)
  assert_equal(scene.series[2].style.extremasize, 5)
  assert_equal(scene.series[2].style.extremaedgewidth, 2.5)
  assert_error("must match the number of samples", function()
    plt.figure():violinplot({ {1,2}, {1,2} }, { centerwidths = { 1 } })
  end)
  assert_error("must match the number of samples", function()
    plt.figure():violinplot({ {1,2}, {1,2} }, { extremasizes = { 2 } })
  end)
  assert_error("must have one entry per sample", function()
    plt.figure():violinplot({ {1,2}, {1,2} },
      { extremaedgewidths = { 1 } })
  end)
end)
