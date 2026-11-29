local plt = require("luaplotlib")

test("polar quiver accepts one head length per vector", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_quiver({ 0, 1 }, { 1, 2 }, { 1, 1 }, { 1, 1 },
    { head = { 2, 8 }, normalize = true })
  local scene = fig:to_scene().polar.series[1]
  assert_equal(scene.style.heads[1], 2)
  assert_equal(scene.style.heads[2], 8)
  local shapes = {}
  for points in fig:to_svg():gmatch('class="polar%-quiver%-head" points="([^"]*)"') do
    shapes[#shapes + 1] = points
  end
  assert_equal(#shapes, 2)
  assert_true(shapes[1] ~= shapes[2])
end)

test("polar quiver head arrays validate length and values", function()
  local fig = plt.figure()
  assert_error("match the number of vectors", function()
    fig:polar_quiver({ 0, 1 }, { 1, 2 }, { 1, 1 }, { 1, 1 }, { head = { 4 } })
  end)
  assert_error("head%[2%] must be >= 0", function()
    fig:polar_quiver({ 0, 1 }, { 1, 2 }, { 1, 1 }, { 1, 1 },
      { head = { 4, -1 } })
  end)
end)
