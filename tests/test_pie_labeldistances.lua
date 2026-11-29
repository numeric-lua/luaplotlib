local plt = require("luaplotlib")

test("pie accepts one label distance per slice", function()
  local fig = plt.figure()
  fig:pie({ 1, 2 }, { labeldistance = { 0.8, 1.5 } })
  assert_equal(fig:to_scene().pie.labeldistances[1], 0.8)
  assert_equal(fig:to_scene().pie.labeldistances[2], 1.5)
  local lines = {}
  for x1, y1, x2, y2 in fig:to_svg():gmatch(
      'class="pie%-label%-line" x1="([%d%.%-]+)" y1="([%d%.%-]+)" x2="([%d%.%-]+)" y2="([%d%.%-]+)"') do
    local dx, dy = tonumber(x2) - tonumber(x1), tonumber(y2) - tonumber(y1)
    lines[#lines + 1] = math.sqrt(dx * dx + dy * dy)
  end
  assert_true(lines[1] < lines[2])
end)

test("pie labeldistance arrays validate length and range", function()
  local fig = plt.figure()
  assert_error("one entry per slice", function()
    fig:pie({ 1, 2 }, { labeldistance = { 1 } })
  end)
  assert_error("labeldistance%[2%] must be <= 2", function()
    fig:pie({ 1, 2 }, { labeldistance = { 1, 3 } })
  end)
end)
