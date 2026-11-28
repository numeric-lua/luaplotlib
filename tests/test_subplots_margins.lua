local plt = require("luaplotlib")

test("subplots accept independent edge margins", function()
  local fig = plt.subplots(1, 2, {
    width = 700, height = 400,
    left = 20, right = 30, top = 15, bottom = 25,
  })
  local scene = fig:to_scene()
  assert_equal(scene.left, 20)
  assert_equal(scene.right, 30)
  assert_equal(scene.bottom, 25)
  assert_equal(scene.top, 15)
  local svg = fig:to_svg()
  local x = tonumber(svg:match('data%-row="1" data%-col="1" transform="translate%(([%d%.%-]+) '))
  assert_equal(x, 20)
end)

test("subplots margins validate non-negative values", function()
  assert_error("subplots left must be non%-negative", function()
    plt.subplots(1, 2, { left = -1 })
  end)
  assert_error("subplots bottom must be non%-negative", function()
    plt.subplots(1, 2, { bottom = "x" })
  end)
end)
