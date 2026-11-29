local plt = require("luaplotlib")

test("quiver accepts one alpha per vector", function()
  local fig = plt.figure()
  fig:quiver({ 1, 2 }, { 1, 2 }, { 1, 1 }, { 1, 1 },
    { alpha = { 0.2, 0.8 } })
  local scene = fig:to_scene().series[1]
  assert_equal(scene.style.alphas[1], 0.2)
  assert_equal(scene.style.alphas[2], 0.8)
  assert_contains(fig:to_svg(), 'stroke-opacity="0.2"')
  assert_contains(fig:to_svg(), 'stroke-opacity="0.8"')
end)

test("quiver alpha arrays validate length and values", function()
  local fig = plt.figure()
  assert_error("match the number of vectors", function()
    fig:quiver({ 1, 2 }, { 1, 2 }, { 1, 1 }, { 1, 1 },
      { alpha = { 0.5 } })
  end)
  assert_error("alpha%[2%] must be <= 1", function()
    fig:quiver({ 1, 2 }, { 1, 2 }, { 1, 1 }, { 1, 1 },
      { alpha = { 0.5, 2 } })
  end)
end)
