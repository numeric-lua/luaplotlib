local plt = require("luaplotlib")

test("boxplot accepts one flier size per sample", function()
  local fig = plt.figure()
  fig:boxplot({ { 1, 2, 3, 4, 20 }, { 1, 2, 3, 4, 30 } },
    { flier_markersize = { 2, 6 } })
  local scene = fig:to_scene()
  assert_equal(scene.series[1].flier_size, 2)
  assert_equal(scene.series[2].flier_size, 6)
  local sizes = {}
  for size in fig:to_svg():gmatch('class="box%-outlier"[^>]*r="([%d%.]+)"') do
    sizes[#sizes + 1] = tonumber(size)
  end
  assert_true(sizes[1] ~= sizes[#sizes])
end)

test("boxplot flier size arrays validate length and values", function()
  local fig = plt.figure()
  assert_error("match the number of samples", function()
    fig:boxplot({ { 1, 2, 3, 20 }, { 1, 2, 3, 30 } },
      { flier_markersize = { 3 } })
  end)
  assert_error("flier_markersize%[2%] must be >= 0.1", function()
    fig:boxplot({ { 1, 2, 3, 20 }, { 1, 2, 3, 30 } },
      { flier_markersize = { 3, 0 } })
  end)
end)
