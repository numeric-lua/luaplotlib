local plt = require("luaplotlib")

test("pie accepts one outline width per slice", function()
  local fig = plt.figure()
  fig:pie({ 1, 2, 3 }, { linewidth = { 1, 3, 5 } })
  local widths = {}
  for width in fig:to_svg():gmatch('class="pie%-slice"[^>]*stroke%-width="([%d%.]+)"') do
    widths[#widths + 1] = tonumber(width)
  end
  assert_equal(widths[1], 1)
  assert_equal(widths[3], 5)
  assert_equal(fig:to_scene().pie.linewidths[2], 3)
end)

test("pie linewidth arrays validate length and values", function()
  local fig = plt.figure()
  assert_error("one entry per slice", function()
    fig:pie({ 1, 2 }, { linewidth = { 1 } })
  end)
  assert_error("linewidth%[2%] must be >= 0", function()
    fig:pie({ 1, 2 }, { linewidth = { 1, -1 } })
  end)
end)
