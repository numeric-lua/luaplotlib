local plt = require("luaplotlib")

test("boxplot mean markers accept fill color arrays", function()
  local fig = plt.figure()
  fig:boxplot({ { 1, 2, 3 }, { 2, 3, 4 } }, {
    showmeans = true, meanline = false, meanmarker = "circle",
    meancolor = "#111111",
    meancolors = { "#ff0000", "#0000ff" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="box%-mean%-marker"[^>]*fill="#ff0000"')
  assert_match(svg, 'class="box%-mean%-marker"[^>]*fill="#0000ff"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.meancolor, "#ff0000")
  assert_equal(scene.series[2].style.meancolor, "#0000ff")
  assert_error("must have one entry per sample", function()
    plt.figure():boxplot({ {1,2,3}, {1,2,3} },
      { meancolors = { "#fff" } })
  end)
  assert_error("#RGB", function()
    plt.figure():boxplot({1,2}, { meancolor = "123" })
  end)
end)

test("polar line singular marker color/width options accept tables", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar({ 0, 1 }, { 2, 3 }, {
    marker = "circle",
    markerfacecolor = { "#ffffff", "#000000" },
    markeredgecolor = { "#ff0000", "#00ff00" },
    markeredgewidth = { 1, 2 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="marker"[^>]*fill="#ffffff"')
  assert_match(svg, 'class="marker"[^>]*fill="#000000"')
  assert_match(svg, 'class="marker"[^>]*stroke="#ff0000" stroke%-width="1"')
  assert_match(svg, 'class="marker"[^>]*stroke="#00ff00" stroke%-width="2"')
  local style = fig:to_scene().polar.series[1].style
  assert_equal(style.markerfacecolors[2], "#000000")
  assert_equal(style.markeredgecolors[2], "#00ff00")
  assert_equal(style.markeredgewidths[2], 2)
  assert_error("must match the number of points", function()
    plt.figure():polar({0,1},{1,2},{ markerfacecolor = { "#fff" } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():polar({0,1},{1,2},{ markeredgecolor = { "#fff" } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():polar({0,1},{1,2},{ markeredgewidth = { 1 } })
  end)
end)
