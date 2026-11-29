local plt = require("luaplotlib")

test("pie accepts one label weight per slice", function()
  local fig = plt.figure()
  fig:pie({ 1, 2 }, { labelweight = { "normal", "bold" } })
  local svg = fig:to_svg()
  local weights = {}
  for weight in svg:gmatch('class="pie%-label"[^>]*font%-weight="([^"]*)"') do
    weights[#weights + 1] = weight
  end
  assert_equal(weights[1], "bold")
  assert_equal(fig:to_scene().pie.labelweights[2], "bold")
end)

test("pie labelweight arrays validate length and values", function()
  local fig = plt.figure()
  assert_error("one entry per slice", function()
    fig:pie({ 1, 2 }, { labelweight = { "bold" } })
  end)
  assert_error("labelweight must be", function()
    fig:pie({ 1, 2 }, { labelweight = { "bold", "heavy" } })
  end)
end)
