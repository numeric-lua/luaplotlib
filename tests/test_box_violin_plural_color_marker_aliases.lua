local plt = require("luaplotlib")

test("boxplot and violin accept plural color and marker aliases", function()
  local box = plt.figure()
  box:boxplot({ { 1, 2, 3 }, { 2, 3, 4 }, { 3, 4, 5 } }, {
    showmedians = true, showmeans = true, meanline = true,
    mediancolors = { "#ff0000", "#00ff00", "#0000ff" },
    meanlinecolors = { "#111111", "#222222", "#333333" },
  })
  local bsvg = box:to_svg()
  assert_match(bsvg, 'class="box%-median"[^>]*stroke="#ff0000"')
  assert_match(bsvg, 'class="box%-median"[^>]*stroke="#0000ff"')
  assert_match(bsvg, 'class="box%-mean%-line"[^>]*stroke="#222222"')
  local bscene = box:to_scene()
  assert_equal(bscene.series[2].style.mediancolor, "#00ff00")
  assert_equal(bscene.series[3].style.meanlinecolor, "#333333")
  assert_error("must have one entry per sample", function()
    plt.figure():boxplot({ {1,2}, {1,2} },
      { mediancolors = { "#fff" } })
  end)
  assert_error("must have one entry per sample", function()
    plt.figure():boxplot({ {1,2}, {1,2} },
      { meanlinecolors = { "#fff" } })
  end)

  local violin = plt.figure()
  violin:violinplot({ { 1, 2, 3 }, { 2, 3, 4 }, { 3, 4, 5 } }, {
    showmeans = true, meanline = false,
    showextrema = true, extremaedgewidth = 1,
    meancolors = { "#ff0000", "#00ff00", "#0000ff" },
    meanmarkers = { "circle", "square", "diamond" },
    extremamarkers = { "circle", "square", "diamond" },
  })
  local vsvg = violin:to_svg()
  assert_match(vsvg, 'class="violin%-mean%-marker"[^>]*fill="#ff0000"')
  assert_match(vsvg, 'class="violin%-mean%-marker"[^>]*fill="#0000ff"')
  assert_match(vsvg, '<rect class="violin%-mean%-marker"')
  assert_match(vsvg, '<polygon class="violin%-extrema"')
  local vscene = violin:to_scene()
  assert_equal(vscene.series[2].style.meancolor, "#00ff00")
  assert_equal(vscene.series[3].style.meanmarker, "diamond")
  assert_equal(vscene.series[3].style.extremamarker, "diamond")
  assert_error("must have one entry per sample", function()
    plt.figure():violinplot({ {1,2}, {1,2} }, { meancolors = { "#fff" } })
  end)
  assert_error("must have one entry per sample", function()
    plt.figure():violinplot({ {1,2}, {1,2} }, { meanmarkers = { "circle" } })
  end)
  assert_error("must have one entry per sample", function()
    plt.figure():violinplot({ {1,2}, {1,2} },
      { extremamarkers = { "circle" } })
  end)
end)
