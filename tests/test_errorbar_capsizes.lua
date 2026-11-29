local plt = require("luaplotlib")

test("errorbar accepts one cap size per point", function()
  local fig = plt.figure()
  fig:errorbar({ 1, 2 }, { 2, 4 }, { 0.5, 0.5 }, nil,
    { capsize = { 2, 8 } })
  local widths = {}
  for x1, x2 in fig:to_svg():gmatch(
      'class="errorbar%-cap" x1="([%d%.%-]+)"[^>]*x2="([%d%.%-]+)"') do
    widths[#widths + 1] = math.abs(tonumber(x2) - tonumber(x1))
  end
  assert_equal(#widths, 4)
  assert_equal(widths[1], 4)
  assert_equal(widths[3], 16)
  local style = fig:to_scene().series[1].style
  assert_equal(style.capsizes[1], 2)
  assert_equal(style.capsizes[2], 8)
end)

test("errorbar capsize arrays validate length and values", function()
  local fig = plt.figure()
  assert_error("match the number of points", function()
    fig:errorbar({ 1, 2 }, { 2, 4 }, { 0.5, 0.5 }, nil,
      { capsize = { 2 } })
  end)
  assert_error("capsize%[2%] must be >= 0", function()
    fig:errorbar({ 1, 2 }, { 2, 4 }, { 0.5, 0.5 }, nil,
      { capsize = { 2, -1 } })
  end)
end)
