local plt = require("luaplotlib")

test("barh accepts error opacity per bar", function()
  local fig = plt.figure()
  fig:barh({ "a", "b" }, { 2, 3 }, {
    xerr = { 0.4, 0.5 }, erroralpha = { 0.3, 0.8 },
  })
  local alphas = {}
  for alpha in fig:to_svg():gmatch('class="barh%-error"[^>]*stroke%-opacity="([%d%.]+)"') do
    alphas[#alphas + 1] = tonumber(alpha)
  end
  assert_equal(alphas[1], 0.3)
  assert_equal(alphas[2], 0.8)
  assert_equal(fig:to_scene().series[1].erroralphas[1], 0.3)
end)

test("barh erroralpha arrays validate length and range", function()
  local fig = plt.figure()
  assert_error("match the number of bars", function()
    fig:barh({ "a", "b" }, { 2, 3 },
      { xerr = { 0.4, 0.5 }, erroralpha = { 0.5 } })
  end)
  assert_error("erroralpha%[2%] must be <= 1", function()
    fig:barh({ "a", "b" }, { 2, 3 },
      { xerr = { 0.4, 0.5 }, erroralpha = { 0.5, 2 } })
  end)
end)
