local plt = require("luaplotlib")

test("3-D lines accept scalar marker and edge styles", function()
  local fig = plt.figure3d()
  fig:plot({ 0, 1, 2 }, { 0, 1, 0 }, { 0, 1, 2 }, {
    marker = "square",
    markeredgecolor = "#ff0000",
    markeredgealpha = 0.5,
    markeredgewidth = 2,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="line3d%-marker"[^>]*stroke="#ff0000" stroke%-width="2" stroke%-opacity="0.5"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].marker, "square")
  assert_equal(scene.series[1].markeredgecolor, "#ff0000")
  assert_equal(scene.series[1].markeredgealpha, 0.5)
  assert_error("plot3 marker must be", function()
    local f = plt.figure3d(); f:plot({0,1},{0,1},{0,1}, { marker = "bad" })
  end)
  assert_error("markeredgecolor must be a", function()
    local f = plt.figure3d(); f:plot({0,1},{0,1},{0,1}, {
      markeredgecolor = "123" })
  end)
  assert_error("must be <= 1", function()
    local f = plt.figure3d(); f:plot({0,1},{0,1},{0,1}, {
      markeredgealpha = 2 })
  end)
end)

test("3-D scatter accepts scalar edge and fill opacity", function()
  local fig = plt.figure3d()
  fig:scatter({ 0, 1, 2 }, { 0, 1, 0 }, { 0, 1, 2 }, {
    markersize = 5,
    edgecolor = "#000000",
    edgealpha = 0.6,
    fillalpha = 0.4,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="scatter3d%-marker"[^>]*fill%-opacity="0.4"')
  assert_match(svg, 'class="scatter3d%-marker"[^>]*stroke="#000000"[^>]*stroke%-opacity="0.6"')
  local scene = fig:to_scene().series[1]
  assert_equal(scene.edgealpha, 0.6)
  assert_equal(scene.fillalpha, 0.4)
  assert_error("must be <= 1", function()
    local f = plt.figure3d(); f:scatter({0},{0},{0}, { edgealpha = 2 })
  end)
  assert_error("must be <= 1", function()
    local f = plt.figure3d(); f:scatter({0},{0},{0}, { fillalpha = 2 })
  end)
end)
