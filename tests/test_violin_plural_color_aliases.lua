local plt = require("luaplotlib")

test("violin accepts plural per-sample color arrays", function()
  local fig = plt.figure()
  fig:violinplot({ { 1, 2, 3 }, { 2, 3, 4 }, { 3, 4, 5 } }, {
    showmedians = true, showmeans = true, meanline = true,
    mediancolors = { "#ff0000", "#00ff00", "#0000ff" },
    meanlinecolors = { "#111111", "#222222", "#333333" },
    quartilecolors = { "#aa0000", "#00aa00", "#0000aa" },
    centercolors = { "#444444", "#555555", "#666666" },
    extremacolors = { "#770000", "#007700", "#000077" },
    extremaedgewidth = 1,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="violin%-median"[^>]*stroke="#ff0000"')
  assert_match(svg, 'class="violin%-median"[^>]*stroke="#0000ff"')
  assert_match(svg, 'class="violin%-mean%-line"[^>]*stroke="#111111"')
  assert_match(svg, 'class="violin%-quartile"[^>]*stroke="#aa0000"')
  assert_match(svg, 'class="violin%-center"[^>]*stroke="#444444"')
  assert_match(svg, 'class="violin%-extrema"[^>]*fill="#770000"')
  local scene = fig:to_scene()
  assert_equal(scene.series[2].style.mediancolor, "#00ff00")
  assert_equal(scene.series[2].style.meanlinecolor, "#222222")
  assert_equal(scene.series[3].style.quartilecolor, "#0000aa")
  assert_equal(scene.series[1].style.centercolor, "#444444")
  assert_equal(scene.series[3].style.extremacolor, "#000077")
  assert_error("must match the number of samples", function()
    plt.figure():violinplot({ {1,2}, {1,2} }, { mediancolors = { "#fff" } })
  end)
  assert_error("must match the number of samples", function()
    plt.figure():violinplot({ {1,2}, {1,2} }, { meanlinecolors = { "#fff" } })
  end)
  assert_error("must match the number of samples", function()
    plt.figure():violinplot({ {1,2}, {1,2} }, { quartilecolors = { "#fff" } })
  end)
  assert_error("must match the number of samples", function()
    plt.figure():violinplot({ {1,2}, {1,2} }, { centercolors = { "#fff" } })
  end)
  assert_error("must match the number of samples", function()
    plt.figure():violinplot({ {1,2}, {1,2} }, { extremacolors = { "#fff" } })
  end)
end)
