local plt = require("luaplotlib")

test("polar contour accepts one line style per level", function()
  local values = {
    { 0, 0, 0, 0 },
    { 0, 1, 1, 0 },
    { 0, 1, 1, 0 },
    { 0, 0, 0, 0 },
  }
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_contour(values, {
    levels = { 0.25, 0.75 }, linestyle = { "dashed", "dotted" },
  })
  local levels = fig:to_scene().polar.contours[1].levels
  assert_equal(levels[1].linestyle, "dashed")
  assert_equal(levels[2].linestyle, "dotted")
  assert_contains(fig:to_svg(), 'stroke-dasharray="6 4"')
  assert_contains(fig:to_svg(), 'stroke-dasharray="1.5 3"')
end)

test("polar contour linestyle arrays validate length and values", function()
  local fig = plt.figure()
  assert_error("match the number of levels", function()
    fig:polar_contour({ { 1, 2 }, { 3, 4 } },
      { levels = { 1.5, 2.5 }, linestyle = { "solid" } })
  end)
  assert_error("one of solid, dashed", function()
    fig:polar_contour({ { 1, 2 }, { 3, 4 } },
      { levels = { 1.5, 2.5 }, linestyle = { "solid", "wavy" } })
  end)
end)
