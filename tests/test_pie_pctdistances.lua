local plt = require("luaplotlib")

test("pie accepts one percentage distance per slice", function()
  local fig = plt.figure()
  fig:pie({ 1, 2 }, { autopct = true, pctdistance = { 0.3, 0.7 } })
  assert_equal(fig:to_scene().pie.pctdistances[1], 0.3)
  assert_equal(fig:to_scene().pie.pctdistances[2], 0.7)
  local xs, ys = {}, {}
  for x, y in fig:to_svg():gmatch(
      'class="pie%-percent" x="([%d%.%-]+)" y="([%d%.%-]+)"') do
    xs[#xs + 1] = tonumber(x)
    ys[#ys + 1] = tonumber(y)
  end
  assert_equal(#xs, 2)
  assert_true(xs[1] ~= xs[2] or ys[1] ~= ys[2])
end)

test("pie pctdistance arrays validate length and range", function()
  local fig = plt.figure()
  assert_error("one entry per slice", function()
    fig:pie({ 1, 2 }, { pctdistance = { 0.5 } })
  end)
  assert_error("pctdistance%[2%] must be >= 0.01", function()
    fig:pie({ 1, 2 }, { pctdistance = { 0.5, 0 } })
  end)
end)
