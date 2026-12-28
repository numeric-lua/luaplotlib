local plt = require("luaplotlib")

test("violin meansizes, barh colors, plot3 line alpha, and imshow alphas", function()
  local violin = plt.figure()
  violin:violinplot({ { 1, 2, 3 }, { 2, 3, 4 } }, {
    showmeans = true, meanline = false,
    meansizes = { 3, 7 },
  })
  local vsvg = violin:to_svg()
  assert_match(vsvg, 'class="violin%-mean%-marker"[^>]*r="3"')
  assert_match(vsvg, 'class="violin%-mean%-marker"[^>]*r="7"')
  assert_equal(violin:to_scene().series[2].style.meansize, 7)
  assert_error("must have one entry per sample", function()
    plt.figure():violinplot({ {1,2}, {1,2} }, { meansizes = { 3 } })
  end)

  local barh = plt.figure()
  barh:barh({ "a", "b" }, { 1, 2 }, {
    colors = { "#ff0000", "#00ff00" },
  })
  local hsvg = barh:to_svg()
  assert_match(hsvg, 'class="barh"[^>]*fill="#ff0000"')
  assert_match(hsvg, 'class="barh"[^>]*fill="#00ff00"')
  assert_error("must have one color per bar", function()
    plt.figure():barh({ "a", "b" }, { 1, 2 }, { colors = { "#fff" } })
  end)

  local plot3 = plt.figure3d({ width = 480, height = 360 })
  plot3:plot({ 1, 2 }, { 1, 2 }, { 1, 2 }, {
    linealpha = 0.5,
  })
  assert_match(plot3:to_svg(), 'stroke%-opacity="0.5"')
  local p3 = plt.figure3d({ width = 480, height = 360 })
  p3:plot({ 1, 2 }, { 1, 2 }, { 1, 2 }, { linealphas = { 0.3, 0.7 } })
  local p3svg = p3:to_svg()
  assert_match(p3svg, 'stroke%-opacity="0.7"')
  local p3style = p3:to_scene().series[1]
  assert_equal(p3style.linealphas[2], 0.7)
  assert_error("must have one entry per point", function()
    plt.figure3d():plot({1,2},{1,2},{1,2},{ linealphas = { 0.5 } })
  end)

  local image = plt.figure()
  image:imshow({ { 1, 2 }, { 3, 4 } }, {
    alphas = { { 0.3, 0.7 }, { 0.5, 1 } },
  })
  local isvg = image:to_svg()
  assert_match(isvg, 'class="heatmap%-cell"[^>]*fill%-opacity="0.3"')
  assert_match(isvg, 'class="heatmap%-cell"[^>]*fill%-opacity="0.7"')
  assert_match(isvg, 'class="heatmap%-cell"[^>]*fill%-opacity="0.5"')
  local scene = image:to_scene().series[1]
  assert_equal(scene.alphas[1][2], 0.7)
  assert_equal(scene.alphas[2][1], 0.5)
  assert_error("must match the value matrix shape", function()
    plt.figure():imshow({ { 1, 2 }, { 3, 4 } }, { alphas = { { 0.5 } } })
  end)
  assert_error("must be <= 1", function()
    plt.figure():imshow({ { 1 } }, { alphas = { { 2 } } })
  end)
end)
