local plt = require("luaplotlib")

test("stem accepts one line width per point", function()
  local fig = plt.figure()
  fig:stem({ 1, 2, 3 }, { 1, 2, 3 }, { linewidth = { 0.5, 1.5, 3 } })
  local widths = {}
  for width in fig:to_svg():gmatch('class="stem%-line"[^>]*stroke%-width="([^"]*)"') do
    widths[#widths + 1] = tonumber(width)
  end
  assert_equal(widths[1], 0.5)
  assert_equal(widths[3], 3)
  local style = fig:to_scene().series[1].style
  assert_equal(style.linewidths[2], 1.5)
end)

test("stem linewidth arrays validate length and values", function()
  local fig = plt.figure()
  assert_error("match the number of points", function()
    fig:stem({ 1, 2 }, { 1, 2 }, { linewidth = { 1 } })
  end)
  assert_error("linewidth%[2%] must be >= 0", function()
    fig:stem({ 1, 2 }, { 1, 2 }, { linewidth = { 1, -1 } })
  end)
end)
