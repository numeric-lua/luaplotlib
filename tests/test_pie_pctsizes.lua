local plt = require("luaplotlib")

test("pie accepts one percentage size per slice", function()
  local fig = plt.figure()
  fig:pie({ 1, 2, 3 }, { autopct = true, pctsize = { 8, 12, 16 } })
  local sizes = {}
  for size in fig:to_svg():gmatch('class="pie%-percent"[^>]*font%-size="([%d%.]+)"') do
    sizes[#sizes + 1] = tonumber(size)
  end
  assert_equal(sizes[1], 8)
  assert_equal(sizes[3], 16)
  assert_equal(fig:to_scene().pie.pctsizes[2], 12)
end)

test("pie pctsize arrays validate length and values", function()
  local fig = plt.figure()
  assert_error("one entry per slice", function()
    fig:pie({ 1, 2 }, { pctsize = { 12 } })
  end)
  assert_error("pctsize%[2%] must be >= 0.1", function()
    fig:pie({ 1, 2 }, { pctsize = { 12, 0 } })
  end)
end)
