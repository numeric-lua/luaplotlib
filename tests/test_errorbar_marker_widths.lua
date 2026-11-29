local plt = require("luaplotlib")

test("errorbar accepts one marker outline width per point", function()
  local fig = plt.figure()
  fig:errorbar({ 1, 2 }, { 2, 4 }, { 0.5, 0.5 }, nil, {
    markeredgecolor = "#000000", markeredgewidth = { 0.5, 3 },
  })
  local widths = {}
  for width in fig:to_svg():gmatch('class="marker"[^>]*stroke%-width="([^"]*)"') do
    widths[#widths + 1] = tonumber(width)
  end
  assert_equal(widths[1], 0.5)
  assert_equal(widths[2], 3)
  local style = fig:to_scene().series[1].style
  assert_equal(style.markeredgewidths[1], 0.5)
  assert_equal(style.markeredgewidths[2], 3)
end)

test("errorbar marker width arrays validate length and values", function()
  local fig = plt.figure()
  assert_error("match the number of points", function()
    fig:errorbar({ 1, 2 }, { 2, 4 }, { 0.5, 0.5 }, nil,
      { markeredgewidth = { 1 } })
  end)
  assert_error("markeredgewidth%[2%] must be >= 0", function()
    fig:errorbar({ 1, 2 }, { 2, 4 }, { 0.5, 0.5 }, nil,
      { markeredgewidth = { 1, -1 } })
  end)
end)
