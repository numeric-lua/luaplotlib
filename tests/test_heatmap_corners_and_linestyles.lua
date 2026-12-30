local plt = require("luaplotlib")

test("imshow and hist2d accept corner/corners and hist2d linestyles matrices", function()
  local image = plt.figure()
  image:imshow({ { 1, 2 }, { 3, 4 } }, { corner = 4 })
  local isvg = image:to_svg()
  assert_match(isvg, 'class="heatmap%-cell"[^>]*rx="4"')
  assert_equal(image:to_scene().series[1].corner, 4)
  image = plt.figure()
  image:imshow({ { 1, 2 }, { 3, 4 } }, {
    corners = { { 2, 4 }, { 6, 8 } },
  })
  isvg = image:to_svg()
  assert_match(isvg, 'class="heatmap%-cell"[^>]*rx="2"')
  assert_match(isvg, 'class="heatmap%-cell"[^>]*rx="8"')
  assert_equal(image:to_scene().series[1].corners[2][1], 6)
  assert_error("must match the value matrix shape", function()
    plt.figure():imshow({ {1,2}, {3,4} }, { corners = { {1} } })
  end)
  assert_error("must be >= 0", function()
    plt.figure():imshow({ {1} }, { corner = -1 })
  end)

  local heat = plt.figure()
  heat:hist2d({ 1, 2, 3, 4 }, { 1, 2, 3, 4 }, {
    bins = 2, show_empty = true, corner = 3,
    linestyles = { { "dashed", "dotted" }, { "solid", "dashed" } },
  })
  local hsvg = heat:to_svg()
  assert_match(hsvg, 'class="hist2d%-cell"[^>]*rx="3"')
  assert_match(hsvg, 'class="hist2d%-cell"[^>]*data%-row="1"[^>]*data%-col="1"[^>]*stroke%-dasharray="6 4"')
  assert_match(hsvg, 'class="hist2d%-cell"[^>]*data%-row="1"[^>]*data%-col="2"[^>]*stroke%-dasharray="2 3"')
  assert_equal(heat:to_scene().series[1].linestyles[2][1], "solid")
  heat = plt.figure()
  heat:hist2d({ 1, 2, 3, 4 }, { 1, 2, 3, 4 }, {
    bins = 2, show_empty = true,
    corners = { { 1, 2 }, { 3, 4 } },
  })
  hsvg = heat:to_svg()
  assert_match(hsvg, 'class="hist2d%-cell"[^>]*rx="1"')
  assert_match(hsvg, 'class="hist2d%-cell"[^>]*rx="4"')
  assert_equal(heat:to_scene().series[1].corners[2][1], 3)
  assert_error("must match the bins_y x bins_x grid", function()
    plt.figure():hist2d({1,2},{1,2},{ bins=2, corners = { {1} } })
  end)
  assert_error("must match the bins_y x bins_x grid", function()
    plt.figure():hist2d({1,2},{1,2},{ bins=2, linestyles = { {"solid"} } })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    plt.figure():hist2d({1,2},{1,2},
      { bins=2, linestyles = { {"solid","solid"}, {"solid","none"} } })
  end)
  assert_error("must be >= 0", function()
    plt.figure():hist2d({1,2},{1,2},{ bins=2, corner = -1 })
  end)
end)
