local plt = require("luaplotlib")

test("bar accepts one error cap size per bar", function()
  local fig = plt.figure()
  fig:bar({ 1, 2 }, { 3, 4 }, {
    yerr = { 0.2, 0.3 }, capsize = { 2, 8 },
  })
  local caps = {}
  for x1, x2 in fig:to_svg():gmatch(
      'class="bar%-error%-cap" x1="([%d%.%-]+)"[^>]*x2="([%d%.%-]+)"') do
    caps[#caps + 1] = math.abs(tonumber(x2) - tonumber(x1))
  end
  assert_true(math.abs(caps[1] - 4) < 1e-6)
  assert_true(math.abs(caps[3] - 16) < 1e-6)
  local scene = fig:to_scene().series[1]
  assert_equal(scene.capsizes[1], 2)
  assert_equal(scene.capsizes[2], 8)
end)

test("bar capsize arrays validate length and values", function()
  local fig = plt.figure()
  assert_error("match the number of bars", function()
    fig:bar({ 1, 2 }, { 3, 4 }, { yerr = 0.2, capsize = { 4 } })
  end)
  assert_error("capsize%[2%] must be >= 0", function()
    fig:bar({ 1, 2 }, { 3, 4 }, { yerr = 0.2, capsize = { 4, -1 } })
  end)
end)
