local plt = require("luaplotlib")

test("errorbar honors plural marker size/edge arrays", function()
  local fig = plt.figure()
  fig:errorbar({ 1, 2 }, { 2, 3 }, { 0.2, 0.3 }, {
    marker = "circle",
    markersizes = { 3, 5 },
    markeredgecolors = { "#ff0000", "#00ff00" },
    markeredgewidths = { 1, 2 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="marker"[^>]*r="3"[^>]*stroke="#ff0000" stroke%-width="1"')
  assert_match(svg, 'class="marker"[^>]*r="5"[^>]*stroke="#00ff00" stroke%-width="2"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.markersizes[2], 5)
  assert_equal(style.markeredgecolors[2], "#00ff00")
  assert_equal(style.markeredgewidths[2], 2)
  assert_error("must match the number of points", function()
    plt.figure():errorbar({1,2},{1,2},{0.1,0.1},{ markersizes = { 3 } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():errorbar({1,2},{1,2},{0.1,0.1},{ markeredgecolors = { "#fff" } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():errorbar({1,2},{1,2},{0.1,0.1},{ markeredgewidths = { 1 } })
  end)
end)

test("stem honors plural marker size/edge width arrays", function()
  local fig = plt.figure()
  fig:stem({ 1, 2 }, { 2, 3 }, {
    marker = "circle",
    markersizes = { 3, 5 },
    markeredgecolor = "#000000",
    markeredgewidths = { 1, 2 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="stem%-marker"[^>]*r="3"[^>]*stroke%-width="1"')
  assert_match(svg, 'class="stem%-marker"[^>]*r="5"[^>]*stroke%-width="2"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.markersizes[2], 5)
  assert_equal(style.markeredgewidths[2], 2)
  assert_error("must match the number of points", function()
    plt.figure():stem({1,2},{1,2},{ markersizes = { 3 } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():stem({1,2},{1,2},{ markeredgewidths = { 1 } })
  end)
end)
