local plt = require("luaplotlib")

test("boxplot mean markers accept independent edge alpha", function()
  local fig = plt.figure()
  fig:boxplot({ { 1, 2, 3 }, { 2, 3, 4 } }, {
    showmeans = true, meanline = false, meanmarker = "circle",
    meanlinecolor = { "#111111", "#222222" },
    meanmarkeralpha = 0.6,
    meanmarkeredgealpha = 0.5,
    meanmarkeredgealphas = { 0.3, 0.8 },
    meanmarkeredgecolors = { "#ff0000", "#0000ff" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="box%-mean%-marker"[^>]*stroke="#ff0000" stroke%-width="1" stroke%-opacity="0.3"')
  assert_match(svg, 'class="box%-mean%-marker"[^>]*stroke="#0000ff" stroke%-width="1" stroke%-opacity="0.8"')
  assert_match(svg, 'class="box%-mean%-marker"[^>]*fill%-opacity="0.6"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.meanmarkeralpha, 0.6)
  assert_equal(scene.series[1].style.meanmarkeredgealpha, 0.3)
  assert_equal(scene.series[2].style.meanmarkeredgealpha, 0.8)
  assert_error("must be <= 1", function()
    plt.figure():boxplot({1,2},{ meanmarkeredgealpha = 2 })
  end)
  assert_error("must have one entry per sample", function()
    plt.figure():boxplot({ {1,2}, {1,2} }, { meanmarkeredgealphas = { 0.5 } })
  end)
end)

test("violin mean markers accept fill and edge alpha", function()
  local fig = plt.figure()
  fig:violinplot({ { 1, 2, 3 }, { 2, 3, 4 } }, {
    showmeans = true, meanline = false, meanmarker = "circle",
    meancolor = "#ff0000",
    meanmarkeralpha = 0.5,
    meanmarkeralphas = { 0.4, 0.8 },
    meanmarkeredgealpha = 0.6,
    meanmarkeredgealphas = { 0.3, 0.9 },
    meanmarkeredgecolors = { "#111111", "#222222" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="violin%-mean%-marker"[^>]*fill="#ff0000" fill%-opacity="0.4"')
  assert_match(svg, 'class="violin%-mean%-marker"[^>]*fill="#ff0000" fill%-opacity="0.8"')
  assert_match(svg, 'class="violin%-mean%-marker"[^>]*stroke%-opacity="0.3"')
  assert_match(svg, 'class="violin%-mean%-marker"[^>]*stroke%-opacity="0.9"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.meanmarkeralpha, 0.4)
  assert_equal(scene.series[2].style.meanmarkeralpha, 0.8)
  assert_equal(scene.series[1].style.meanmarkeredgealpha, 0.3)
  assert_equal(scene.series[2].style.meanmarkeredgealpha, 0.9)
  assert_error("must be <= 1", function()
    plt.figure():violinplot({1,2},{ meanmarkeralpha = 2 })
  end)
  assert_error("must be <= 1", function()
    plt.figure():violinplot({1,2},{ meanmarkeredgealpha = 2 })
  end)
  assert_error("must have one entry per sample", function()
    plt.figure():violinplot({ {1,2}, {1,2} },
      { meanmarkeralphas = { 0.5 } })
  end)
end)
