local plt = require("luaplotlib")

test("stem accepts one marker size per point", function()
  local fig = plt.figure()
  fig:stem({ 1, 2, 3 }, { 1, 2, 3 }, { markersize = { 2, 4, 7 } })
  local radii = {}
  for radius in fig:to_svg():gmatch(
      'class="stem%-marker"[^>]*r="([%d%.%-]+)"') do
    radii[#radii + 1] = tonumber(radius)
  end
  assert_equal(radii[1], 2)
  assert_equal(radii[3], 7)
  local style = fig:to_scene().series[1].style
  assert_equal(style.markersizes[2], 4)
end)

test("stem markersize arrays validate length and values", function()
  local fig = plt.figure()
  assert_error("match the number of points", function()
    fig:stem({ 1, 2 }, { 1, 2 }, { markersize = { 4 } })
  end)
  assert_error("markersize%[2%] must be >= 0.1", function()
    fig:stem({ 1, 2 }, { 1, 2 }, { markersize = { 4, 0 } })
  end)
end)
