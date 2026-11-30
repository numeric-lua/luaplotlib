local plt = require("luaplotlib")

test("bar accepts one error color per bar", function()
  local fig = plt.figure()
  fig:bar({ 1, 2 }, { 3, 4 }, {
    yerr = { 0.2, 0.3 }, ecolor = { "#ff0000", "#00ff00" },
  })
  local colors = {}
  for color in fig:to_svg():gmatch('class="bar%-error"[^>]*stroke="([^"]*)"') do
    colors[#colors + 1] = color
  end
  assert_equal(colors[1], "#ff0000")
  assert_equal(colors[2], "#00ff00")
  assert_equal(fig:to_scene().series[1].ecolors[2], "#00ff00")
end)

test("bar ecolor arrays validate length and colors", function()
  local fig = plt.figure()
  assert_error("match the number of bars", function()
    fig:bar({ 1, 2 }, { 3, 4 }, { yerr = 0.2, ecolor = { "#ff0000" } })
  end)
  assert_error("must be a #RGB", function()
    fig:bar({ 1, 2 }, { 3, 4 },
      { yerr = 0.2, ecolor = { "#ff0000", "123" } })
  end)
end)
