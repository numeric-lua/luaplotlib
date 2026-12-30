local plt = require("luaplotlib")

test("imshow, hist2d, and polar_heatmap accept edge color/alpha matrices", function()
  local image = plt.figure()
  image:imshow({ { 1, 2 }, { 3, 4 } }, {
    edgecolors = { { "#ff0000", "#00ff00" }, { "#0000ff", "#ffff00" } },
    edgealphas = { { 0.4, 0.8 }, { 0.2, 0.6 } },
  })
  local isvg = image:to_svg()
  assert_match(isvg, 'class="heatmap%-cell"[^>]*stroke="#ff0000" stroke%-width="1" stroke%-opacity="0.4"')
  assert_match(isvg, 'class="heatmap%-cell"[^>]*stroke="#00ff00" stroke%-width="1" stroke%-opacity="0.8"')
  local iscene = image:to_scene().series[1]
  assert_equal(iscene.edgecolors[2][1], "#0000ff")
  assert_equal(iscene.edgealphas[1][2], 0.8)
  assert_error("must match the value matrix shape", function()
    plt.figure():imshow({ {1,2}, {3,4} }, { edgecolors = { { "#fff" } } })
  end)
  assert_error("must match the value matrix shape", function()
    plt.figure():imshow({ {1,2}, {3,4} }, { edgealphas = { { 0.5 } } })
  end)
  assert_error("must be <= 1", function()
    plt.figure():imshow({ {1} }, { edgealphas = { { 2 } } })
  end)

  local heat = plt.figure()
  heat:hist2d({ 1, 2, 3, 4 }, { 1, 2, 3, 4 }, {
    bins = 2, show_empty = true,
    edgecolors = { { "#ff0000", "#00ff00" }, { "#0000ff", "#ffff00" } },
    edgealphas = { { 0.4, 0.8 }, { 0.2, 0.6 } },
  })
  local hsvg = heat:to_svg()
  assert_match(hsvg, 'class="hist2d%-cell"[^>]*data%-row="1"[^>]*data%-col="1"[^>]*stroke="#ff0000" stroke%-width="0.5" stroke%-opacity="0.4"')
  assert_match(hsvg, 'class="hist2d%-cell"[^>]*data%-row="2"[^>]*data%-col="2"[^>]*stroke="#ffff00" stroke%-width="0.5" stroke%-opacity="0.6"')
  local hscene = heat:to_scene().series[1]
  assert_equal(hscene.edgecolors[2][1], "#0000ff")
  assert_equal(hscene.edgealphas[1][2], 0.8)
  assert_error("must match the bins_y x bins_x grid", function()
    plt.figure():hist2d({1,2},{1,2},{ bins=2, edgecolors = { { "#fff" } } })
  end)
  assert_error("must match the bins_y x bins_x grid", function()
    plt.figure():hist2d({1,2},{1,2},{ bins=2, edgealphas = { { 0.5 } } })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_heatmap({ { 1, 2 }, { 3, 4 } }, {
    edgecolors = { { "#ff0000", "#00ff00" }, { "#0000ff", "#ffff00" } },
    edgealphas = { { 0.4, 0.8 }, { 0.2, 0.6 } },
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="polar%-heatmap%-cell"[^>]*data%-row="1"[^>]*data%-col="1"[^>]*stroke="#ff0000".*stroke%-opacity="0.4"')
  assert_match(psvg, 'class="polar%-heatmap%-cell"[^>]*data%-row="2"[^>]*data%-col="2"[^>]*stroke="#ffff00".*stroke%-opacity="0.6"')
  local pscene = polar:to_scene().polar.heatmaps[1]
  assert_equal(pscene.edgecolors[2][1], "#0000ff")
  assert_equal(pscene.edgealphas[1][2], 0.8)
  assert_error("must match the value matrix shape", function()
    plt.figure():polar_heatmap({ {1,2}, {3,4} },
      { edgecolors = { { "#fff" } } })
  end)
  assert_error("must match the value matrix shape", function()
    plt.figure():polar_heatmap({ {1,2}, {3,4} },
      { edgealphas = { { 0.5 } } })
  end)
end)
