local plt = require("luaplotlib")

test("imshow and hist2d accept hatch and hatches matrices", function()
  local image = plt.figure()
  image:imshow({ { 1, 2 }, { 3, 4 } }, { hatch = "/" })
  local isvg = image:to_svg()
  assert_match(isvg, 'class="heatmap%-cell"[^>]*fill="url%(#hatch%-2f%-')
  assert_match(isvg, '<pattern id="hatch%-2f%-')
  assert_equal(image:to_scene().series[1].hatch, "/")
  image = plt.figure()
  image:imshow({ { 1, 2 }, { 3, 4 } }, {
    hatches = { { "|", "-" }, { "+", "." } },
  })
  isvg = image:to_svg()
  assert_match(isvg, 'class="heatmap%-cell"[^>]*fill="url%(#hatch%-7c%-')
  assert_match(isvg, 'class="heatmap%-cell"[^>]*fill="url%(#hatch%-2b%-')
  assert_equal(image:to_scene().series[1].hatches[2][2], ".")
  assert_error("must match the value matrix shape", function()
    plt.figure():imshow({ {1,2}, {3,4} }, { hatches = { { "/" } } })
  end)
  assert_error("must be /", function()
    plt.figure():imshow({ {1} }, { hatch = "?" })
  end)

  local heat = plt.figure()
  heat:hist2d({ 1, 2, 3, 4 }, { 1, 2, 3, 4 }, {
    bins = 2, show_empty = true, hatch = "x",
  })
  local hsvg = heat:to_svg()
  assert_match(hsvg, 'class="hist2d%-cell"[^>]*fill="url%(#hatch%-78%-')
  assert_equal(heat:to_scene().series[1].hatch, "x")
  heat = plt.figure()
  heat:hist2d({ 1, 2, 3, 4 }, { 1, 2, 3, 4 }, {
    bins = 2, show_empty = true,
    hatches = { { "o", "." }, { "+", "|" } },
  })
  hsvg = heat:to_svg()
  assert_match(hsvg, 'class="hist2d%-cell"[^>]*fill="url%(#hatch%-6f%-')
  assert_equal(heat:to_scene().series[1].hatches[2][1], "+")
  assert_error("must match the bins_y x bins_x grid", function()
    plt.figure():hist2d({1,2},{1,2},{ bins=2, hatches = { { "/" } } })
  end)
  assert_error("must be /", function()
    plt.figure():hist2d({1,2},{1,2},{ bins=2, hatch = "?" })
  end)
end)

test("quiver and polar_quiver accept per-vector pivots", function()
  local q1 = plt.figure()
  q1:quiver({ 0, 1 }, { 0, 1 }, { 1, 1 }, { 1, -1 }, { pivot = "tail" })
  local q2 = plt.figure()
  q2:quiver({ 0, 1 }, { 0, 1 }, { 1, 1 }, { 1, -1 }, {
    pivots = { "tail", "tip" },
  })
  assert_equal(q2:to_scene().series[1].pivots[2], "tip")
  assert_true(q1:to_svg() ~= q2:to_svg())
  assert_error("must match the number of vectors", function()
    plt.figure():quiver({0,1},{0,1},{1,1},{1,1},{ pivots = { "tail" } })
  end)
  assert_error("must be 'tail', 'middle', or 'tip'", function()
    plt.figure():quiver({0,1},{0,1},{1,1},{1,1},{ pivots = { "bad", "tip" } })
  end)

  local p1 = plt.figure({ width = 480, height = 480 })
  p1:polar_quiver({ 0, 1 }, { 2, 3 }, { 1, 0 }, { 0, 1 }, { pivot = "tail" })
  local p2 = plt.figure({ width = 480, height = 480 })
  p2:polar_quiver({ 0, 1 }, { 2, 3 }, { 1, 0 }, { 0, 1 }, {
    pivots = { "middle", "tip" },
  })
  assert_equal(p2:to_scene().polar.series[1].pivots[1], "middle")
  assert_true(p1:to_svg() ~= p2:to_svg())
  assert_error("must match the number of vectors", function()
    plt.figure():polar_quiver({0,1},{1,2},{1,1},{1,1},{ pivots = { "tip" } })
  end)
  assert_error("must be 'tail', 'middle', or 'tip'", function()
    plt.figure():polar_quiver({0,1},{1,2},{1,1},{1,1},
      { pivots = { "bad", "tail" } })
  end)
end)
