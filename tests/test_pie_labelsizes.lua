local plt = require("luaplotlib")

test("pie accepts one label size per slice", function()
  local fig = plt.figure()
  fig:pie({ 1, 2, 3 }, { labelsize = { 9, 13, 17 } })
  local sizes = {}
  for size in fig:to_svg():gmatch('class="pie%-label"[^>]*font%-size="([%d%.]+)"') do
    sizes[#sizes + 1] = tonumber(size)
  end
  assert_equal(sizes[1], 9)
  assert_equal(sizes[3], 17)
  assert_equal(fig:to_scene().pie.labelsizes[2], 13)
end)

test("pie labelsize arrays validate length and values", function()
  local fig = plt.figure()
  assert_error("one entry per slice", function()
    fig:pie({ 1, 2 }, { labelsize = { 12 } })
  end)
  assert_error("labelsize%[2%] must be >= 0.1", function()
    fig:pie({ 1, 2 }, { labelsize = { 12, 0 } })
  end)
end)
