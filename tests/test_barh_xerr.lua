local plt = require("luaplotlib")

test("barh accepts horizontal x errors", function()
  local fig = plt.figure()
  fig:barh({ "a", "b" }, { 3, 5 }, { xerr = { 0.5, 1.0 } })
  assert_contains(fig:to_svg(), 'class="barh-error"')
  local scene = fig:to_scene().series[1]
  assert_equal(scene.xerr_lower[1], 0.5)
  assert_equal(scene.xerr_upper[2], 1.0)
  assert_contains(fig:to_svg(), 'data-xerr="true"')
end)

test("barh xerr accepts asymmetric forms and validates errors", function()
  local fig = plt.figure()
  fig:barh({ "a" }, { 2 },
    { xerr = { lower = { 0.2 }, upper = { 0.7 } } })
  assert_true(fig:to_scene().series[1].xerr_asymmetric)
  assert_error("same length as x and y", function()
    fig:barh({ "a", "b" }, { 2, 3 }, { xerr = { 0.2 } })
  end)
end)
