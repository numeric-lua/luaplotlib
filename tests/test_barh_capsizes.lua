local plt = require("luaplotlib")

test("barh accepts one error cap size per bar", function()
  local fig = plt.figure()
  fig:barh({ "a", "b" }, { 2, 3 }, {
    xerr = { 0.4, 0.5 }, capsize = { 2, 8 },
  })
  local caps = {}
  for y1, y2 in fig:to_svg():gmatch(
      'class="barh%-error%-cap" x1="[^"]*" y1="([%d%.%-]+)" x2="[^"]*" y2="([%d%.%-]+)"') do
    caps[#caps + 1] = math.abs(tonumber(y2) - tonumber(y1))
  end
  assert_true(math.abs(caps[1] - 4) < 1e-6)
  assert_true(math.abs(caps[3] - 16) < 1e-6)
  local scene = fig:to_scene().series[1]
  assert_equal(scene.capsizes[1], 2)
  assert_equal(scene.capsizes[2], 8)
end)

test("barh capsize arrays validate length and values", function()
  local fig = plt.figure()
  assert_error("match the number of bars", function()
    fig:barh({ "a", "b" }, { 2, 3 },
      { xerr = { 0.4, 0.5 }, capsize = { 4 } })
  end)
  assert_error("capsize%[2%] must be >= 0", function()
    fig:barh({ "a", "b" }, { 2, 3 },
      { xerr = { 0.4, 0.5 }, capsize = { 4, -1 } })
  end)
end)
