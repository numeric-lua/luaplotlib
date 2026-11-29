local plt = require("luaplotlib")

test("polar quiver accepts one alpha per vector", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_quiver({ 0, 1 }, { 1, 2 }, { 1, 1 }, { 1, 1 },
    { alpha = { 0.2, 0.8 }, normalize = true })
  local scene = fig:to_scene().polar.series[1]
  assert_equal(scene.style.alphas[1], 0.2)
  assert_equal(scene.style.alphas[2], 0.8)
  assert_contains(fig:to_svg(), 'stroke-opacity="0.2"')
  assert_contains(fig:to_svg(), 'stroke-opacity="0.8"')
end)

test("polar quiver alpha arrays validate length and values", function()
  local fig = plt.figure()
  assert_error("match the number of vectors", function()
    fig:polar_quiver({ 0, 1 }, { 1, 2 }, { 1, 1 }, { 1, 1 },
      { alpha = { 0.5 } })
  end)
  assert_error("alpha%[2%] must be <= 1", function()
    fig:polar_quiver({ 0, 1 }, { 1, 2 }, { 1, 1 }, { 1, 1 },
      { alpha = { 0.5, 2 } })
  end)
end)
