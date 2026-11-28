local plt = require("luaplotlib")

test("scatter accepts per-point marker rotations", function()
  local fig = plt.figure()
  fig:scatter({ 1, 2, 3 }, { 1, 2, 3 }, {
    marker = "square", markerangle = { 0, 30, 60 },
  })
  local svg = fig:to_svg()
  assert_contains(svg, 'class="marker-rotation"')
  assert_match(svg, 'transform="rotate%(30 ')
  local scene = fig:to_scene().series[1]
  assert_equal(scene.style.markerangles[2], 30)
end)

test("polar scatter marker angles are supported", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_scatter({ 0, 1 }, { 1, 2 }, {
    marker = "triangle", markerangle = 45,
  })
  assert_contains(fig:to_svg(), 'class="marker-rotation"')
  local scene = fig:to_scene().polar.series[1]
  assert_equal(scene.style.markerangles[1], 45)
end)

test("scatter markerangle arrays validate length and values", function()
  local fig = plt.figure()
  assert_error("match the number of points", function()
    fig:scatter({ 1, 2 }, { 1, 2 }, { markerangle = { 10 } })
  end)
  assert_error("markerangle%[2%] must be a number", function()
    fig:scatter({ 1, 2 }, { 1, 2 }, { markerangle = { 10, "x" } })
  end)
end)
