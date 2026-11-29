local plt = require("luaplotlib")

test("stem accepts one marker face color per point", function()
  local fig = plt.figure()
  fig:stem({ 1, 2 }, { 1, 2 }, {
    marker = "square", markerfacecolor = { "#ff0000", "#00ff00" },
  })
  local fills = {}
  for fill in fig:to_svg():gmatch(
      'class="stem%-marker"[^>]*fill="([^"]*)"') do
    fills[#fills + 1] = fill
  end
  assert_equal(fills[1], "#ff0000")
  assert_equal(fills[2], "#00ff00")
  local style = fig:to_scene().series[1].style
  assert_equal(style.markerfacecolors[2], "#00ff00")
end)

test("stem marker face color arrays validate length and colors", function()
  local fig = plt.figure()
  assert_error("match the number of points", function()
    fig:stem({ 1, 2 }, { 1, 2 }, { markerfacecolor = { "#ff0000" } })
  end)
  assert_error("must be a #RGB", function()
    fig:stem({ 1, 2 }, { 1, 2 }, { markerfacecolor = { "#ff0000", "123" } })
  end)
end)
