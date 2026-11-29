local plt = require("luaplotlib")

test("barh accepts one left origin per bar", function()
  local fig = plt.figure()
  fig:barh({ "a", "b" }, { 2, 3 }, { left = { 1, 4 } })
  local scene = fig:to_scene().series[1]
  assert_equal(scene.lefts[1], 1)
  assert_equal(scene.lefts[2], 4)
  local xs = {}
  for x in fig:to_svg():gmatch('class="barh" x="([%d%.%-]+)"') do
    xs[#xs + 1] = tonumber(x)
  end
  assert_true(xs[2] > xs[1])
end)

test("barh left arrays validate length", function()
  local fig = plt.figure()
  assert_error("match the number of bars", function()
    fig:barh({ "a", "b" }, { 2, 3 }, { left = { 1 } })
  end)
end)
