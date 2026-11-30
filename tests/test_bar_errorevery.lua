local plt = require("luaplotlib")

test("bar decimates vertical error bars", function()
  local fig = plt.figure()
  fig:bar({ 1, 2, 3, 4 }, { 2, 3, 4, 5 }, {
    yerr = { 0.1, 0.2, 0.3, 0.4 }, errorevery = 2,
  })
  local lines = 0
  for _ in fig:to_svg():gmatch('class="bar%-error"') do lines = lines + 1 end
  assert_equal(lines, 2)
  assert_contains(fig:to_svg(), 'data-errorevery="2"')
  assert_equal(fig:to_scene().series[1].errorevery, 2)
end)

test("bar error style options require yerr", function()
  local fig = plt.figure()
  assert_error("require yerr", function()
    fig:bar({ 1 }, { 2 }, { erroralpha = 0.5 })
  end)
  assert_error("errorevery must be >= 1", function()
    fig:bar({ 1 }, { 2 }, { yerr = 0.2, errorevery = 0 })
  end)
end)
