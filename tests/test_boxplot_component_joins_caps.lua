local plt = require("luaplotlib")

test("boxplot boxes and whiskers accept joins and caps", function()
  local fig = plt.figure()
  fig:boxplot({ { 1, 2, 3, 4 }, { 2, 3, 4, 5 } }, {
    notch = true, linewidth = 1.5,
    showmeans = true, meanline = true, meanlinecap = "round",
    boxlinejoin = "miter",
    boxlinejoins = { "round", "bevel" },
    whiskerlinecap = "butt",
    whiskerlinecaps = { "round", "square" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="box box%-notch"[^>]*stroke%-linejoin="round"')
  assert_match(svg, 'class="box box%-notch"[^>]*stroke%-linejoin="bevel"')
  assert_match(svg, 'class="box%-whisker"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="box%-whisker"[^>]*stroke%-linecap="square"')
  assert_match(svg, 'class="box%-mean%-line"[^>]*stroke%-linecap="round"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.boxlinejoin, "round")
  assert_equal(scene.series[2].style.boxlinejoin, "bevel")
  assert_equal(scene.series[1].style.whiskerlinecap, "round")
  assert_equal(scene.series[2].style.whiskerlinecap, "square")
  assert_equal(scene.series[1].style.meanlinecap, "round")
  assert_error("must be miter, round, or bevel", function()
    plt.figure():boxplot({ { 1, 2, 3 } }, { boxlinejoin = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():boxplot({ { 1, 2, 3 } }, { whiskerlinecap = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():boxplot({ { 1, 2, 3 } }, { meanlinecap = "bad" })
  end)
  assert_error("must have one entry per sample", function()
    plt.figure():boxplot({ { 1, 2, 3 }, { 1, 2, 3 } },
      { boxlinejoins = { "round" } })
  end)
  assert_error("must have one entry per sample", function()
    plt.figure():boxplot({ { 1, 2, 3 }, { 1, 2, 3 } },
      { whiskerlinecaps = { "round" } })
  end)
end)
