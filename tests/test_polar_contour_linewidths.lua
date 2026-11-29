local plt = require("luaplotlib")

test("polar contour accepts one line width per level", function()
  local values = {
    { 0, 0, 0, 0 },
    { 0, 1, 1, 0 },
    { 0, 1, 1, 0 },
    { 0, 0, 0, 0 },
  }
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_contour(values, {
    levels = { 0.25, 0.75 }, linewidth = { 1, 4 },
  })
  local levels = fig:to_scene().polar.contours[1].levels
  assert_equal(levels[1].linewidth, 1)
  assert_equal(levels[2].linewidth, 4)
  assert_match(fig:to_svg(), 'class="polar%-contour%-line"[^>]*stroke%-width="4"')
end)

test("polar contour linewidth arrays validate length and values", function()
  local fig = plt.figure()
  assert_error("match the number of levels", function()
    fig:polar_contour({ { 1, 2 }, { 3, 4 } },
      { levels = { 1.5, 2.5 }, linewidth = { 1 } })
  end)
  assert_error("linewidth%[2%] must be >= 0", function()
    fig:polar_contour({ { 1, 2 }, { 3, 4 } },
      { levels = { 1.5, 2.5 }, linewidth = { 1, -1 } })
  end)
end)
