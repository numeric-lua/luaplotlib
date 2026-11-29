local plt = require("luaplotlib")

test("barh accepts one error line width per bar", function()
  local fig = plt.figure()
  fig:barh({ "a", "b" }, { 2, 3 }, {
    xerr = { 0.4, 0.5 }, elinewidth = { 1, 3 },
  })
  local widths = {}
  for width in fig:to_svg():gmatch('class="barh%-error"[^>]*stroke%-width="([%d%.]+)"') do
    widths[#widths + 1] = tonumber(width)
  end
  assert_equal(widths[1], 1)
  assert_equal(widths[2], 3)
  assert_equal(fig:to_scene().series[1].elinewidths[2], 3)
end)

test("barh elinewidth arrays validate length and values", function()
  local fig = plt.figure()
  assert_error("match the number of bars", function()
    fig:barh({ "a", "b" }, { 2, 3 },
      { xerr = { 0.4, 0.5 }, elinewidth = { 1 } })
  end)
  assert_error("elinewidth%[2%] must be >= 0", function()
    fig:barh({ "a", "b" }, { 2, 3 },
      { xerr = { 0.4, 0.5 }, elinewidth = { 1, -1 } })
  end)
end)
