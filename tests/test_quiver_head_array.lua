local plt = require("luaplotlib")

test("quiver accepts one head length per vector", function()
  local fig = plt.figure()
  fig:quiver({ 1, 2 }, { 1, 2 }, { 1, 1 }, { 1, 1 }, { head = { 2, 8 } })
  local scene = fig:to_scene().series[1]
  assert_equal(scene.style.heights, nil)
  assert_equal(scene.style.heads[1], 2)
  assert_equal(scene.style.heads[2], 8)
  local polygons = {}
  for points in fig:to_svg():gmatch('class="quiver%-head" points="([^"]*)"') do
    polygons[#polygons + 1] = points
  end
  assert_equal(#polygons, 2)
  assert_true(polygons[1] ~= polygons[2])
end)

test("quiver head arrays validate length and values", function()
  local fig = plt.figure()
  assert_error("match the number of vectors", function()
    fig:quiver({ 1, 2 }, { 1, 2 }, { 1, 1 }, { 1, 1 }, { head = { 4 } })
  end)
  assert_error("head%[2%] must be >= 0", function()
    fig:quiver({ 1, 2 }, { 1, 2 }, { 1, 1 }, { 1, 1 },
      { head = { 4, -1 } })
  end)
end)
