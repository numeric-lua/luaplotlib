local plt = require("luaplotlib")

test("polar quiver accepts a configurable head width ratio", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_quiver({ 0 }, { 1 }, { 1 }, { 1 },
    { head = 8, headwidth = 2.0 })
  local svg = fig:to_svg()
  assert_contains(svg, 'data-headwidth="2"')
  local scene = fig:to_scene().polar.series[1]
  assert_equal(scene.style.headwidth, 2)
end)

test("polar quiver headwidth validates non-negative values", function()
  local fig = plt.figure()
  assert_error("headwidth must be >= 0", function()
    fig:polar_quiver({ 0 }, { 1 }, { 1 }, { 1 }, { headwidth = -1 })
  end)
end)
