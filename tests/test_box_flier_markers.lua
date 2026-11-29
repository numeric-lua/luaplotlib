local plt = require("luaplotlib")

test("boxplot accepts one flier marker per sample", function()
  local fig = plt.figure()
  fig:boxplot({ { 1, 2, 3, 4, 20 }, { 1, 2, 3, 4, 30 } },
    { flier_marker = { "circle", "square" } })
  local scene = fig:to_scene()
  assert_equal(scene.series[1].flier_marker, "circle")
  assert_equal(scene.series[2].flier_marker, "square")
  assert_contains(fig:to_svg(), 'class="box-outlier"')
  assert_match(fig:to_svg(), '<rect class="box%-outlier"')
end)

test("boxplot flier marker arrays validate length and names", function()
  local fig = plt.figure()
  assert_error("match the number of samples", function()
    fig:boxplot({ { 1, 2, 3, 20 }, { 1, 2, 3, 30 } },
      { flier_marker = { "circle" } })
  end)
  assert_error("marker must be circle", function()
    fig:boxplot({ { 1, 2, 3, 20 }, { 1, 2, 3, 30 } },
      { flier_marker = { "circle", "hexagon" } })
  end)
end)
