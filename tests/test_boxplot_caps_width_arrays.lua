local plt = require("luaplotlib")

test("boxplot accepts median/mean line caps and width arrays", function()
  local fig = plt.figure()
  fig:boxplot({ { 1, 2, 3 }, { 2, 3, 4 }, { 3, 4, 5 } }, {
    showmedians = true, showmeans = true, meanline = true,
    medianlinecap = "square",
    medianlinecaps = { "round", "square", "butt" },
    meanlinecaps = { "square", "round", "butt" },
    medianwidths = { 2, 3, 4 },
    whiskerwidths = { 1, 2, 3 },
    capwidths = { 2, 3, 4 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="box%-median"[^>]*stroke%-width="2" stroke%-linecap="round"')
  assert_match(svg, 'class="box%-median"[^>]*stroke%-width="4"')
  assert_match(svg, 'class="box%-mean%-line"[^>]*stroke%-linecap="square"')
  assert_match(svg, 'class="box%-whisker"[^>]*stroke%-width="3"')
  assert_match(svg, 'class="box%-cap"[^>]*stroke%-width="4"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.medianlinecap, "round")
  assert_equal(scene.series[2].style.medianlinecap, "square")
  assert_equal(scene.series[3].style.meanlinecap, "butt")
  assert_equal(scene.series[3].style.medianwidth, 4)
  assert_equal(scene.series[2].style.whiskerwidth, 2)
  assert_equal(scene.series[3].style.capwidth, 4)
  assert_error("must be round, butt, or square", function()
    plt.figure():boxplot({ {1,2}, {1,2} },
      { medianlinecaps = { "bad", "round" } })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():boxplot({ {1,2}, {1,2} },
      { meanlinecaps = { "round", "bad" } })
  end)
  assert_error("must be >= 0", function()
    plt.figure():boxplot({ {1,2}, {1,2} },
      { medianwidths = { -1, 2 } })
  end)
  assert_error("must have one entry per sample", function()
    plt.figure():boxplot({ {1,2}, {1,2} }, { capwidths = { 1 } })
  end)
end)
