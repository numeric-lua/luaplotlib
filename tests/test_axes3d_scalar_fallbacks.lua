local plt = require("luaplotlib")

test("3-D surface accepts scalar wire widths and column line style", function()
  local fig = plt.figure3d()
  fig:surface({ 0, 1, 2 }, { 0, 1 }, { { 0, 1, 0 }, { 1, 0, 1 } }, {
    wirewidth = 2, colwidth = 3, collinestyle = "dotted",
    wirecolor = "#ff0000", colcolor = "#0000ff",
  })
  local svg = fig:to_svg()
  assert_match(svg, '<line[^>]*stroke="#ff0000" stroke%-width="2"')
  assert_match(svg, '<line[^>]*stroke="#0000ff" stroke%-width="3" stroke%-dasharray="2 3"')
  local series = fig:to_scene().series[1]
  assert_equal(series.wirewidth, 2)
  assert_equal(series.colwidth, 3)
  assert_equal(series.collinestyle, "dotted")
  assert_error("surface wirewidth must be non%-negative", function()
    local f = plt.figure3d(); f:surface({0,1},{0,1},{{0,1},{1,0}},
      { wirewidth = -1 })
  end)
  assert_error("surface colwidth must be non%-negative", function()
    local f = plt.figure3d(); f:surface({0,1},{0,1},{{0,1},{1,0}},
      { colwidth = -1 })
  end)
  assert_error("collinestyle must be solid", function()
    local f = plt.figure3d(); f:surface({0,1},{0,1},{{0,1},{1,0}},
      { collinestyle = "bad" })
  end)
end)

test("3-D line markers accept face color and fill opacity", function()
  local fig = plt.figure3d()
  fig:plot({ 0, 1, 2 }, { 0, 1, 0 }, { 0, 1, 2 }, {
    marker = "circle", markerfacecolor = "#ff0000", markerfillalpha = 0.3,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="line3d%-marker"[^>]*fill="#ff0000" fill%-opacity="0.3"')
  local series = fig:to_scene().series[1]
  assert_equal(series.markerfacecolor, "#ff0000")
  assert_equal(series.markerfillalpha, 0.3)
  assert_error("must be a #RGB", function()
    local f = plt.figure3d(); f:plot({0,1},{0,1},{0,1}, {
      markerfacecolor = "123" })
  end)
  assert_error("must be <= 1", function()
    local f = plt.figure3d(); f:plot({0,1},{0,1},{0,1}, {
      markerfillalpha = 2 })
  end)
end)
