local plt = require("luaplotlib")

test("scatter3 and plot3 accept plural alpha/width aliases", function()
  local s = plt.figure3d({ width = 480, height = 360 })
  s:scatter({ 1, 2 }, { 1, 2 }, { 1, 2 }, {
    edgewidths = { 1, 3 }, alphas = { 0.4, 0.8 }, edgecolor = "#111111",
  })
  local ssvg = s:to_svg()
  assert_match(ssvg, 'class="scatter3d%-marker"[^>]*stroke%-width="3"')
  assert_match(ssvg, 'class="scatter3d%-marker"[^>]*fill%-opacity="0.8"')
  assert_error("must have one entry per point", function()
    plt.figure3d():scatter({1,2},{1,2},{1,2},{ edgewidths = { 1 } })
  end)
  assert_error("must have one entry per point", function()
    plt.figure3d():scatter({1,2},{1,2},{1,2},{ alphas = { 0.5 } })
  end)

  local p = plt.figure3d({ width = 480, height = 360 })
  p:plot({ 1, 2 }, { 1, 2 }, { 1, 2 }, { alphas = { 0.3, 0.7 } })
  local psvg = p:to_svg()
  assert_match(psvg, 'stroke%-opacity="0.7"')
  assert_error("must have one entry per point", function()
    plt.figure3d():plot({1,2},{1,2},{1,2},{ alphas = { 0.5 } })
  end)
end)

test("imshow and polar_heatmap accept linestyles matrices", function()
  local image = plt.figure()
  image:imshow({ { 1, 2 }, { 3, 4 } }, {
    edgecolor = "#111111",
    linestyles = { { "dashed", "dotted" }, { "solid", "dashed" } },
  })
  local isvg = image:to_svg()
  assert_match(isvg, 'class="heatmap%-cell"[^>]*stroke%-dasharray="6 4"')
  assert_match(isvg, 'class="heatmap%-cell"[^>]*stroke%-dasharray="2 3"')
  assert_equal(image:to_scene().series[1].linestyles[2][2], "dashed")
  assert_error("must match the value matrix shape", function()
    plt.figure():imshow({ {1,2}, {3,4} }, { linestyles = { { "solid" } } })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    plt.figure():imshow({ {1} }, { linestyles = { { "none" } } })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_heatmap({ { 1, 2 }, { 3, 4 } }, {
    linestyles = { { "dashed", "dotted" }, { "solid", "dashed" } },
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="polar%-heatmap%-cell"[^>]*stroke%-dasharray="6 4"')
  assert_match(psvg, 'class="polar%-heatmap%-cell"[^>]*stroke%-dasharray="2 3"')
  assert_equal(polar:to_scene().polar.heatmaps[1].linestyles[2][2], "dashed")
  assert_error("must match the value matrix shape", function()
    plt.figure():polar_heatmap({ {1,2}, {3,4} }, { linestyles = { { "solid" } } })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    plt.figure():polar_heatmap({ {1} }, { linestyles = { { "none" } } })
  end)
end)
