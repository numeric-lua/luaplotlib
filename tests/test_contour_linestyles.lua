local plt = require("luaplotlib")

test("contour accepts one line style per level", function()
  local values = {
    { 0, 0, 0, 0 },
    { 0, 1, 1, 0 },
    { 0, 1, 1, 0 },
    { 0, 0, 0, 0 },
  }
  local fig = plt.figure()
  fig:contour(values, {
    levels = { 0.25, 0.75 },
    linestyle = { "dashed", "dotted" },
  })
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.linestyle, "dashed")
  assert_equal(scene.series[2].style.linestyle, "dotted")
  assert_contains(fig:to_svg(), 'stroke-dasharray="6 4"')
  assert_contains(fig:to_svg(), 'stroke-dasharray="2 3"')
end)

test("contour linestyle arrays validate length and values", function()
  local fig = plt.figure()
  assert_error("match the number of levels", function()
    fig:contour({ { 1, 2 }, { 3, 4 } },
      { levels = { 1.5, 2.5 }, linestyle = { "solid" } })
  end)
  assert_error("invalid contour linestyle", function()
    fig:contour({ { 1, 2 }, { 3, 4 } },
      { levels = { 1.5, 2.5 }, linestyle = { "solid", "wavy" } })
  end)
end)
