local plt = require("luaplotlib")

test("stem accepts one marker outline width per point", function()
  local fig = plt.figure()
  fig:stem({ 1, 2 }, { 1, 2 }, {
    marker = "square", markeredgecolor = "#000000",
    markeredgewidth = { 0.5, 3 },
  })
  local widths = {}
  for width in fig:to_svg():gmatch(
      'class="stem%-marker"[^>]*stroke%-width="([^"]*)"') do
    widths[#widths + 1] = tonumber(width)
  end
  assert_equal(widths[1], 0.5)
  assert_equal(widths[2], 3)
  assert_equal(fig:to_scene().series[1].style.markeredgewidths[2], 3)
end)

test("stem marker width arrays validate length and values", function()
  local fig = plt.figure()
  assert_error("match the number of points", function()
    fig:stem({ 1, 2 }, { 1, 2 }, { markeredgewidth = { 1 } })
  end)
  assert_error("markeredgewidth%[2%] must be >= 0", function()
    fig:stem({ 1, 2 }, { 1, 2 }, { markeredgewidth = { 1, -1 } })
  end)
end)
