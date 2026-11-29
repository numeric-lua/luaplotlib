local plt = require("luaplotlib")

test("single-series bar accepts one width per bar", function()
  local fig = plt.figure()
  fig:bar({ 1, 2 }, { 3, 5 }, { width = { 0.3, 0.8 } })
  local widths = {}
  for width in fig:to_svg():gmatch('class="bar" x="[^"]*" y="[^"]*" width="([%d%.%-]+)"') do
    widths[#widths + 1] = tonumber(width)
  end
  assert_true(widths[1] < widths[2])
  local scene = fig:to_scene().series[1]
  assert_equal(scene.widths[1], 0.3)
  assert_equal(scene.widths[2], 0.8)
end)

test("bar width arrays require a single series", function()
  local fig = plt.figure()
  assert_error("single, non%-grouped", function()
    fig:bar({ 1, 2 }, { { 1, 2 }, { 3, 4 } }, { width = { 0.3, 0.8 } })
  end)
  assert_error("match the number of bars", function()
    fig:bar({ 1, 2 }, { 3, 5 }, { width = { 0.3 } })
  end)
end)
