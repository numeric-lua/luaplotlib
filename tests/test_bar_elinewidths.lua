local plt = require("luaplotlib")

test("bar accepts one error width per bar", function()
  local fig = plt.figure()
  fig:bar({ 1, 2 }, { 3, 4 }, {
    yerr = { 0.2, 0.3 }, elinewidth = { 1, 3 },
  })
  local widths = {}
  for width in fig:to_svg():gmatch('class="bar%-error"[^>]*stroke%-width="([%d%.]+)"') do
    widths[#widths + 1] = tonumber(width)
  end
  assert_equal(widths[1], 1)
  assert_equal(widths[2], 3)
  assert_equal(fig:to_scene().series[1].elinewidths[2], 3)
end)

test("bar elinewidth arrays validate length and values", function()
  local fig = plt.figure()
  assert_error("match the number of bars", function()
    fig:bar({ 1, 2 }, { 3, 4 }, { yerr = 0.2, elinewidth = { 1 } })
  end)
  assert_error("elinewidth%[2%] must be >= 0", function()
    fig:bar({ 1, 2 }, { 3, 4 },
      { yerr = 0.2, elinewidth = { 1, -1 } })
  end)
end)
