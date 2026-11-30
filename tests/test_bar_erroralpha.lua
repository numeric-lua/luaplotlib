local plt = require("luaplotlib")

test("bar accepts error opacity per bar", function()
  local fig = plt.figure()
  fig:bar({ 1, 2 }, { 3, 4 }, {
    yerr = { 0.2, 0.3 }, erroralpha = { 0.4, 0.9 },
  })
  local alphas = {}
  for alpha in fig:to_svg():gmatch('class="bar%-error"[^>]*stroke%-opacity="([%d%.]+)"') do
    alphas[#alphas + 1] = tonumber(alpha)
  end
  assert_equal(alphas[1], 0.4)
  assert_equal(alphas[2], 0.9)
  assert_equal(fig:to_scene().series[1].erroralphas[1], 0.4)
end)

test("bar erroralpha arrays validate length and range", function()
  local fig = plt.figure()
  assert_error("match the number of bars", function()
    fig:bar({ 1, 2 }, { 3, 4 }, { yerr = 0.2, erroralpha = { 0.4 } })
  end)
  assert_error("erroralpha%[2%] must be <= 1", function()
    fig:bar({ 1, 2 }, { 3, 4 }, { yerr = 0.2, erroralpha = { 0.4, 2 } })
  end)
end)
