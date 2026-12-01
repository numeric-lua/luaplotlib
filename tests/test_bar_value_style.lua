local plt = require("luaplotlib")

local function value_tag(fig, class)
  return fig:to_svg():match('<text class="' .. class .. '"[^>]*>[^<]*</text>')
end

test("bar values accept color, size, and weight", function()
  local fig = plt.figure()
  fig:bar({ 1, 2 }, { 3, 4 }, {
    show_values = true, valuecolor = "#ff0000",
    valuesize = 14, valueweight = "bold",
  })
  local tag = value_tag(fig, "bar%-value")
  assert_contains(tag, 'font-size="14"')
  assert_contains(tag, 'fill="#ff0000"')
  assert_contains(tag, 'font-weight="bold"')
  local scene = fig:to_scene().series[1]
  assert_equal(scene.valuecolor, "#ff0000")
  assert_equal(scene.valuesize, 14)
  assert_equal(scene.valueweight, "bold")
end)

test("bar values accept a pixel offset", function()
  local base = plt.figure()
  base:bar({ 1 }, { 3 }, { show_values = true })
  local shifted = plt.figure()
  shifted:bar({ 1 }, { 3 }, { show_values = true, valueoffset = 20 })
  local function y(fig)
    return tonumber(value_tag(fig, "bar%-value"):match(' y="([%d%.%-]+)"'))
  end
  assert_true(y(shifted) < y(base))
  assert_equal(shifted:to_scene().series[1].valueoffset, 20)
end)

test("bar values accept string and function formats", function()
  local string_fig = plt.figure()
  string_fig:bar({ 1 }, { 3.14159 }, {
    show_values = true, valueformat = "%.2f units",
  })
  assert_contains(value_tag(string_fig, "bar%-value"), ">3.14 units</text>")

  local function_fig = plt.figure()
  function_fig:bar({ 1 }, { 2.5 }, {
    show_values = true,
    valueformat = function(value) return "v=" .. tostring(value) end,
  })
  assert_contains(value_tag(function_fig, "bar%-value"), ">v=2.5</text>")
  assert_error("valueformat must be", function()
    string_fig:bar({ 1 }, { 2 }, { valueformat = 42 })
  end)
end)

test("bar value options validate", function()
  local fig = plt.figure()
  assert_error("valuecolor must be a", function()
    fig:bar({ 1 }, { 2 }, { valuecolor = "123" })
  end)
  assert_error("valuesize must be >= 0.1", function()
    fig:bar({ 1 }, { 2 }, { valuesize = 0 })
  end)
  assert_error("valueweight must be", function()
    fig:bar({ 1 }, { 2 }, { valueweight = "heavy" })
  end)
  assert_error("valueoffset must be >= 0", function()
    fig:bar({ 1 }, { 2 }, { valueoffset = -1 })
  end)
end)

test("barh values share the configured styling and format", function()
  local fig = plt.figure()
  fig:barh({ "a", "b" }, { 2, 3 }, {
    show_values = true, valuecolor = "#00ff00", valuesize = 12,
    valueweight = "bold", valueoffset = 10, valueformat = "%.1f",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="barh%-value"[^>]*font%-size="12"[^>]*fill="#00ff00"[^>]*font%-weight="bold">2.0</text>')
  local scene = fig:to_scene().series[1]
  assert_equal(scene.valuecolor, "#00ff00")
  assert_equal(scene.valuesize, 12)
  assert_equal(scene.valueoffset, 10)
end)
