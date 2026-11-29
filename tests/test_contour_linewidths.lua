local plt = require("luaplotlib")

test("contour accepts one line width per level", function()
  local values = {
    { 0, 0, 0, 0 },
    { 0, 1, 1, 0 },
    { 0, 1, 1, 0 },
    { 0, 0, 0, 0 },
  }
  local fig = plt.figure()
  fig:contour(values, { levels = { 0.25, 0.75 }, linewidth = { 1, 4 } })
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.linewidth, 1)
  assert_equal(scene.series[2].style.linewidth, 4)
  assert_match(fig:to_svg(), 'class="contour%-segment"[^>]*stroke%-width="4"')
end)

test("contour linewidth arrays validate length and values", function()
  local fig = plt.figure()
  assert_error("match the number of levels", function()
    fig:contour({ { 1, 2 }, { 3, 4 } },
      { levels = { 1.5, 2.5 }, linewidth = { 1 } })
  end)
  assert_error("linewidth%[2%] must be >= 0", function()
    fig:contour({ { 1, 2 }, { 3, 4 } },
      { levels = { 1.5, 2.5 }, linewidth = { 1, -1 } })
  end)
end)
