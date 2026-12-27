local plt = require("luaplotlib")

test("violin accepts per-sample line caps and median/quartile widths", function()
  local fig = plt.figure()
  fig:violinplot({ { 1, 2, 3 }, { 2, 3, 4 }, { 3, 4, 5 } }, {
    showmedians = true, showmeans = true, meanline = true,
    medianlinecaps = { "round", "square", "butt" },
    quartilelinecaps = { "square", "round", "butt" },
    centerlinecaps = { "butt", "round", "square" },
    meanlinecaps = { "square", "butt", "round" },
    medianwidths = { 2, 3, 4 },
    quartilewidths = { 1, 1.5, 2 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="violin%-median"[^>]*stroke%-width="2" stroke%-linecap="round"')
  assert_match(svg, 'class="violin%-median"[^>]*stroke%-width="4"')
  assert_match(svg, 'class="violin%-quartile"[^>]*stroke%-width="2"')
  assert_match(svg, 'class="violin%-quartile"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="violin%-center"[^>]*stroke%-linecap="square"')
  assert_match(svg, 'class="violin%-mean%-line"[^>]*stroke%-linecap="square"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.medianlinecap, "round")
  assert_equal(scene.series[2].style.quartilelinecap, "round")
  assert_equal(scene.series[3].style.centerlinecap, "square")
  assert_equal(scene.series[1].style.meanlinecap, "square")
  assert_equal(scene.series[3].style.medianwidth, 4)
  assert_equal(scene.series[2].style.quartilewidth, 1.5)
  assert_error("must be round, butt, or square", function()
    plt.figure():violinplot({ {1,2}, {1,2} },
      { medianlinecaps = { "bad", "round" } })
  end)
  assert_error("must have one entry per sample", function()
    plt.figure():violinplot({ {1,2}, {1,2} }, { meanlinecaps = { "round" } })
  end)
  assert_error("must be >= 0", function()
    plt.figure():violinplot({ {1,2}, {1,2} }, { medianwidths = { -1, 2 } })
  end)
  assert_error("must have one entry per sample", function()
    plt.figure():violinplot({ {1,2}, {1,2} }, { quartilewidths = { 1 } })
  end)
end)
