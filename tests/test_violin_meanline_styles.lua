local plt = require("luaplotlib")

test("violin mean lines accept width, alpha, and cap", function()
  local fig = plt.figure()
  fig:violinplot({ { 1, 2, 3, 4 }, { 2, 3, 4, 5 } }, {
    showmeans = true, meanline = true,
    meanlinecolor = { "#dc2626", "#2563eb" },
    meanlinestyle = "dotted",
    meanlinewidth = 2,
    meanlinewidths = { 1.5, 3.5 },
    meanlinealpha = 0.6,
    meanlinealphas = { 0.3, 0.8 },
    meanlinecap = "round",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="violin%-mean%-line"[^>]*stroke%-width="1.5" stroke%-dasharray="2 3" stroke%-opacity="0.3" stroke%-linecap="round"')
  assert_match(svg, 'class="violin%-mean%-line"[^>]*stroke%-width="3.5" stroke%-dasharray="2 3" stroke%-opacity="0.8" stroke%-linecap="round"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.meanlinewidth, 1.5)
  assert_equal(scene.series[2].style.meanlinewidth, 3.5)
  assert_equal(scene.series[1].style.meanlinealpha, 0.3)
  assert_equal(scene.series[2].style.meanlinealpha, 0.8)
  assert_equal(scene.series[1].style.meanlinecap, "round")
  assert_error("must be >= 0", function()
    plt.figure():violinplot({ { 1, 2, 3 } }, { meanlinewidth = -1 })
  end)
  assert_error("must be <= 1", function()
    plt.figure():violinplot({ { 1, 2, 3 } }, { meanlinealpha = 2 })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():violinplot({ { 1, 2, 3 } }, { meanlinecap = "bad" })
  end)
  assert_error("must have one entry per sample", function()
    plt.figure():violinplot({ { 1, 2, 3 }, { 1, 2, 3 } },
      { meanlinewidths = { 2 } })
  end)
  assert_error("must have one entry per sample", function()
    plt.figure():violinplot({ { 1, 2, 3 }, { 1, 2, 3 } },
      { meanlinealphas = { 0.5 } })
  end)
end)
