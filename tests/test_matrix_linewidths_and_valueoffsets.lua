local plt = require("luaplotlib")

test("imshow, hist2d, and polar_heatmap accept linewidths matrices", function()
  local image = plt.figure()
  image:imshow({ { 1, 2 }, { 3, 4 } }, {
    edgecolor = "#111111",
    linewidths = { { 1, 2 }, { 3, 4 } },
  })
  local isvg = image:to_svg()
  assert_match(isvg, 'class="heatmap%-cell"[^>]*stroke%-width="2"')
  assert_match(isvg, 'class="heatmap%-cell"[^>]*stroke%-width="4"')
  assert_equal(image:to_scene().series[1].linewidths[2][1], 3)
  assert_error("must match the value matrix shape", function()
    plt.figure():imshow({ {1,2}, {3,4} }, { linewidths = { {1} } })
  end)
  assert_error("must be >= 0", function()
    plt.figure():imshow({ {1} }, { linewidths = { { -1 } } })
  end)

  local heat = plt.figure()
  heat:hist2d({ 1, 2, 3, 4 }, { 1, 2, 3, 4 }, {
    bins = 2,
    show_empty = true,
    linewidths = { { 1, 2 }, { 3, 4 } },
  })
  local hsvg = heat:to_svg()
  assert_match(hsvg, 'class="hist2d%-cell"[^>]*stroke%-width="2"')
  assert_match(hsvg, 'class="hist2d%-cell"[^>]*stroke%-width="4"')
  assert_equal(heat:to_scene().series[1].linewidths[2][1], 3)
  assert_error("must match the bins_y x bins_x grid", function()
    plt.figure():hist2d({1,2},{1,2},{ bins=2, linewidths = { {1} } })
  end)
  assert_error("must be >= 0", function()
    plt.figure():hist2d({1,2},{1,2},
      { bins=2, linewidths = { {1,1}, {1,-1} } })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_heatmap({ { 1, 2 }, { 3, 4 } }, {
    linewidths = { { 1, 2 }, { 3, 4 } },
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="polar%-heatmap%-cell"[^>]*stroke%-width="2"')
  assert_match(psvg, 'class="polar%-heatmap%-cell"[^>]*stroke%-width="4"')
  assert_equal(polar:to_scene().polar.heatmaps[1].linewidths[2][1], 3)
  assert_error("must match the value matrix shape", function()
    plt.figure():polar_heatmap({ {1,2}, {3,4} }, { linewidths = { {1} } })
  end)
  assert_error("must be >= 0", function()
    plt.figure():polar_heatmap({ {1} }, { linewidths = { { -1 } } })
  end)
end)

test("bar, barh, and polar_bar accept valueoffsets arrays", function()
  local bar = plt.figure()
  bar:bar({ "a", "b" }, { 1, 2 }, {
    show_values = true, valueoffsets = { 2, 8 },
  })
  assert_equal(bar:to_scene().series[1].valueoffsets[2], 8)
  assert_error("must match the number of bars", function()
    plt.figure():bar({ "a", "b" }, { 1, 2 }, { valueoffsets = { 2 } })
  end)

  local barh = plt.figure()
  barh:barh({ "a", "b" }, { 1, 2 }, {
    show_values = true, valueoffsets = { 2, 8 },
  })
  assert_equal(barh:to_scene().series[1].valueoffsets[2], 8)
  assert_error("must match the number of bars", function()
    plt.figure():barh({ "a", "b" }, { 1, 2 }, { valueoffsets = { 2 } })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_bar({ 0, 1 }, { 2, 3 }, {
    show_values = true, valueoffsets = { 2, 8 },
  })
  assert_equal(polar:to_scene().polar.series[1].valueoffsets[2], 8)
  assert_error("must match the number of bars", function()
    plt.figure():polar_bar({ 0, 1 }, { 1, 2 }, { valueoffsets = { 2 } })
  end)
end)
