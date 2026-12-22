local plt = require("luaplotlib")

test("boxplot mean lines accept style, width, and alpha", function()
  local fig = plt.figure()
  fig:boxplot({ { 1, 2, 3, 4 }, { 2, 3, 4, 5 } }, {
    showmeans = true, meanline = true,
    meanlinecolor = { "#dc2626", "#2563eb" },
    meanlinestyle = "dotted",
    meanlinestyles = { "dotted", "dashed" },
    meanlinewidth = 3,
    meanlinewidths = { 2, 4 },
    meanlinealpha = 0.5,
    meanlinealphas = { 0.3, 0.7 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="box%-mean%-line"[^>]*stroke%-width="2" stroke%-dasharray="2 3" stroke%-opacity="0.3"')
  assert_match(svg, 'class="box%-mean%-line"[^>]*stroke%-width="4" stroke%-dasharray="4 2" stroke%-opacity="0.7"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.meanlinestyle, "dotted")
  assert_equal(scene.series[2].style.meanlinestyle, "dashed")
  assert_equal(scene.series[1].style.meanlinewidth, 2)
  assert_equal(scene.series[2].style.meanlinewidth, 4)
  assert_equal(scene.series[1].style.meanlinealpha, 0.3)
  assert_equal(scene.series[2].style.meanlinealpha, 0.7)
  assert_error("must be solid, dashed, or dotted", function()
    plt.figure():boxplot({ { 1, 2, 3 } }, { meanlinestyle = "bad" })
  end)
  assert_error("must be >= 0", function()
    plt.figure():boxplot({ { 1, 2, 3 } }, { meanlinewidth = -1 })
  end)
  assert_error("must be <= 1", function()
    plt.figure():boxplot({ { 1, 2, 3 } }, { meanlinealpha = 2 })
  end)
  assert_error("must have one entry per sample", function()
    plt.figure():boxplot({ { 1, 2, 3 }, { 1, 2, 3 } },
      { meanlinestyles = { "dashed" } })
  end)
  assert_error("must have one entry per sample", function()
    plt.figure():boxplot({ { 1, 2, 3 }, { 1, 2, 3 } },
      { meanlinewidths = { 2 } })
  end)
  assert_error("must have one entry per sample", function()
    plt.figure():boxplot({ { 1, 2, 3 }, { 1, 2, 3 } },
      { meanlinealphas = { 0.5 } })
  end)
end)
