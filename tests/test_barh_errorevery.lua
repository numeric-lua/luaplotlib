local plt = require("luaplotlib")

test("barh decimates horizontal error bars", function()
  local fig = plt.figure()
  fig:barh({ "a", "b", "c" }, { 1, 2, 3 }, {
    xerr = { 0.1, 0.2, 0.3 }, errorevery = 2,
  })
  local lines = 0
  for _ in fig:to_svg():gmatch('class="barh%-error"') do lines = lines + 1 end
  assert_equal(lines, 2)
  assert_equal(fig:to_scene().series[1].errorevery, 2)
  assert_error("errorevery must be >= 1", function()
    fig:barh({ "a" }, { 1 }, { xerr = 0.1, errorevery = 0 })
  end)
end)

test("barh error style options require xerr", function()
  local fig = plt.figure()
  assert_error("require xerr", function()
    fig:barh({ "a" }, { 1 }, { ecolor = "#ff0000" })
  end)
end)
