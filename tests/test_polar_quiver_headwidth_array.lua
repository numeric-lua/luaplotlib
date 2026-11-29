local plt = require("luaplotlib")

test("polar quiver accepts one head width ratio per vector", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_quiver({ 0, 1 }, { 1, 2 }, { 1, 1 }, { 1, 1 },
    { head = 8, headwidth = { 0.2, 2 }, normalize = true })
  local scene = fig:to_scene().polar.series[1]
  assert_equal(scene.style.headwidths[1], 0.2)
  assert_equal(scene.style.headwidths[2], 2)
  local shapes = {}
  for points in fig:to_svg():gmatch('class="polar%-quiver%-head" points="([^"]*)"') do
    shapes[#shapes + 1] = points
  end
  assert_equal(#shapes, 2)
  assert_true(shapes[1] ~= shapes[2])
end)

test("polar quiver headwidth arrays validate length and values", function()
  local fig = plt.figure()
  assert_error("match the number of vectors", function()
    fig:polar_quiver({ 0, 1 }, { 1, 2 }, { 1, 1 }, { 1, 1 },
      { headwidth = { 1 } })
  end)
  assert_error("headwidth%[2%] must be >= 0", function()
    fig:polar_quiver({ 0, 1 }, { 1, 2 }, { 1, 1 }, { 1, 1 },
      { headwidth = { 1, -1 } })
  end)
end)
