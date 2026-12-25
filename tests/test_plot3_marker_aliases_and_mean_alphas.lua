local plt = require("luaplotlib")

test("plot3 singular marker options accept tables", function()
  local fig = plt.figure3d({ width = 480, height = 360 })
  fig:plot({ 1, 2 }, { 1, 2 }, { 1, 2 }, {
    marker = "square",
    markerfacecolor = { "#ffffff", "#000000" },
    markeredgecolor = { "#ff0000", "#00ff00" },
    markeredgewidth = { 1, 2 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="line3d%-marker"[^>]*fill="#ffffff"')
  assert_match(svg, 'class="line3d%-marker"[^>]*fill="#000000"')
  assert_match(svg, 'class="line3d%-marker"[^>]*stroke="#ff0000" stroke%-width="1"')
  assert_match(svg, 'class="line3d%-marker"[^>]*stroke="#00ff00" stroke%-width="2"')
  local style = fig:to_scene().series[1]
  assert_equal(style.markerfacecolors[2], "#000000")
  assert_equal(style.markeredgecolors[2], "#00ff00")
  assert_equal(style.markeredgewidths[2], 2)
  assert_error("must have one entry per point", function()
    plt.figure3d():plot({1,2},{1,2},{1,2},{ markerfacecolor = { "#fff" } })
  end)
  assert_error("must have one entry per point", function()
    plt.figure3d():plot({1,2},{1,2},{1,2},{ markeredgecolor = { "#fff" } })
  end)
  assert_error("must have one entry per point", function()
    plt.figure3d():plot({1,2},{1,2},{1,2},{ markeredgewidth = { 1 } })
  end)
end)

test("boxplot and violin accept scalar marker fill alpha", function()
  local box = plt.figure()
  box:boxplot({ { 1, 2, 3 }, { 2, 3, 4 } }, {
    showmeans = true, meanline = false, meanmarker = "circle",
    meancolor = "#ff0000", meanmarkeralpha = 0.5,
  })
  assert_match(box:to_svg(),
    'class="box%-mean%-marker"[^>]*fill%-opacity="0.5"')
  assert_equal(box:to_scene().series[1].style.meanmarkeralpha, 0.5)
  assert_error("must be <= 1", function()
    plt.figure():boxplot({1,2},{ meanmarkeralpha = 2 })
  end)

  local violin = plt.figure()
  violin:violinplot({ { 1, 2, 3 }, { 2, 3, 4 } }, {
    showextrema = true, extremaalpha = 0.4,
    extremaedgecolors = { "#000000", "#000000" }, extremaedgewidth = 1,
  })
  assert_match(violin:to_svg(),
    'class="violin%-extrema"[^>]*fill%-opacity="0.4"')
  assert_equal(violin:to_scene().series[1].style.extremaalpha, 0.4)
  assert_error("must be <= 1", function()
    plt.figure():violinplot({1,2},{ extremaalpha = 2 })
  end)
end)
