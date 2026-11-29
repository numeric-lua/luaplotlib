local plt = require("luaplotlib")

test("polar errorbar accepts one cap size per point", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_errorbar({ 0, math.pi / 2 }, { 2, 4 }, { 0.5, 0.5 },
    { capsize = { 2, 8 } })
  local scene = fig:to_scene().polar.series[1]
  assert_equal(scene.style.capsizes[1], 2)
  assert_equal(scene.style.capsizes[2], 8)
  local lengths = {}
  for x1, y1, x2, y2 in fig:to_svg():gmatch(
      'class="polar%-errorbar%-cap" x1="([%d%.%-]+)" y1="([%d%.%-]+)" x2="([%d%.%-]+)" y2="([%d%.%-]+)"') do
    local dx, dy = tonumber(x2) - tonumber(x1), tonumber(y2) - tonumber(y1)
    lengths[#lengths + 1] = string.format("%.2f", math.sqrt(dx * dx + dy * dy))
  end
  table.sort(lengths)
  assert_true(lengths[1] ~= lengths[#lengths])
end)

test("polar errorbar capsize arrays validate length and values", function()
  local fig = plt.figure()
  assert_error("match the number of points", function()
    fig:polar_errorbar({ 0, 1 }, { 2, 3 }, { 0.5, 0.5 },
      { capsize = { 2 } })
  end)
  assert_error("capsize%[2%] must be >= 0", function()
    fig:polar_errorbar({ 0, 1 }, { 2, 3 }, { 0.5, 0.5 },
      { capsize = { 2, -1 } })
  end)
end)
