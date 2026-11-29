local plt = require("luaplotlib")

test("boxplot accepts one flier color per sample", function()
  local fig = plt.figure()
  fig:boxplot({ { 1, 2, 3, 4, 20 }, { 1, 2, 3, 4, 30 } },
    { flier_color = { "#ff0000", "#00ff00" } })
  local scene = fig:to_scene()
  assert_equal(scene.series[1].flier_color, "#ff0000")
  assert_equal(scene.series[2].flier_color, "#00ff00")
  local fills = {}
  for fill in fig:to_svg():gmatch('class="box%-outlier"[^>]*fill="([^"]*)"') do
    fills[#fills + 1] = fill
  end
  assert_equal(fills[1], "#ff0000")
  assert_equal(fills[#fills], "#00ff00")
end)

test("boxplot flier color arrays validate length and colors", function()
  local fig = plt.figure()
  assert_error("match the number of samples", function()
    fig:boxplot({ { 1, 2, 3, 20 }, { 1, 2, 3, 30 } },
      { flier_color = { "#ff0000" } })
  end)
  assert_error("must be a #RGB", function()
    fig:boxplot({ { 1, 2, 3, 20 }, { 1, 2, 3, 30 } },
      { flier_color = { "#ff0000", "123" } })
  end)
end)
