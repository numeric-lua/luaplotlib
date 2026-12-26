local plt = require("luaplotlib")

test("boxplot mean markers accept scalar edge color and width", function()
  local fig = plt.figure()
  fig:boxplot({ { 1, 2, 3 }, { 2, 3, 4 } }, {
    showmeans = true, meanline = false, meanmarker = "circle",
    meanmarkeredgecolor = "#ff0000",
    meanmarkeredgewidth = 2,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="box%-mean%-marker"[^>]*stroke="#ff0000" stroke%-width="2"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.meanmarkeredgecolor, "#ff0000")
  assert_equal(scene.series[1].style.meanmarkeredgewidth, 2)
  assert_error("must be >= 0", function()
    plt.figure():boxplot({1,2},{ meanmarkeredgewidth = -1 })
  end)
  assert_error("#RGB", function()
    plt.figure():boxplot({1,2},{ meanmarkeredgecolor = "123" })
  end)
end)

test("violin mean markers accept scalar/array edge color and width", function()
  local fig = plt.figure()
  fig:violinplot({ { 1, 2, 3 }, { 2, 3, 4 } }, {
    showmeans = true, meanline = false, meanmarker = "circle",
    meanmarkeredgecolor = "#0000ff",
    meanmarkeredgewidth = 3,
    meanmarkeredgewidths = { 2, 4 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="violin%-mean%-marker"[^>]*stroke="#0000ff" stroke%-width="2"')
  assert_match(svg, 'class="violin%-mean%-marker"[^>]*stroke="#0000ff" stroke%-width="4"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.meanmarkeredgecolor, "#0000ff")
  assert_equal(scene.series[1].style.meanmarkeredgewidth, 2)
  assert_equal(scene.series[2].style.meanmarkeredgewidth, 4)
  assert_error("must be >= 0", function()
    plt.figure():violinplot({1,2},{ meanmarkeredgewidth = -1 })
  end)
  assert_error("must have one entry per sample", function()
    plt.figure():violinplot({ {1,2}, {1,2} },
      { meanmarkeredgewidths = { 1 } })
  end)
end)
