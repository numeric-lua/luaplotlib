local plt = require("luaplotlib")

local function count_match(text, pattern)
  local count = 0
  for _ in text:gmatch(pattern) do count = count + 1 end
  return count
end

test("bar and barh value boxes accept outline line styles", function()
  local fig = plt.figure()
  fig:bar({ 1, 2 }, { 3, 4 }, {
    show_values = true, valuebackgroundcolor = "#ffffff",
    valuebackgroundedgecolor = "#000000", valuebackgroundedgewidth = 1,
    valuebackgroundlinestyle = "dashed",
    valuebackgroundlinestyles = { "dashed", "dotted" },
  })
  fig:barh({ "a", "b" }, { 2, 3 }, {
    show_values = true, valuebackgroundcolor = "#ffffff",
    valuebackgroundedgecolor = "#000000", valuebackgroundedgewidth = 1,
    valuebackgroundlinestyle = "dotted",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="bar%-value%-background"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="bar%-value%-background"[^>]*stroke%-dasharray="2 3"')
  assert_match(svg, 'class="barh%-value%-background"[^>]*stroke%-dasharray="2 3"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.valuebackgroundlinestyle, "dashed")
  assert_equal(scene.series[1].style.valuebackgroundlinestyles[2], "dotted")
  assert_equal(scene.series[2].style.valuebackgroundlinestyle, "dotted")
  assert_error("must be solid, dashed, or dotted", function()
    local f = plt.figure(); f:bar({1},{2},{ show_values = true,
      valuebackgroundlinestyle = "bad" })
  end)
  assert_error("one value per bar", function()
    local f = plt.figure(); f:bar({1,2},{2,3},{ show_values = true,
      valuebackgroundlinestyles = { "dashed" } })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    local f = plt.figure(); f:barh({"a","b"},{2,3},{ show_values = true,
      valuebackgroundlinestyles = { "bad", "solid" } })
  end)
end)

test("hist and polar bar value boxes accept outline line styles", function()
  local hist = plt.figure()
  hist:hist({ 1, 2, 3 }, {
    bins = 3, show_values = true, valuebackgroundcolor = "#ffffff",
    valuebackgroundedgecolor = "#000000", valuebackgroundedgewidth = 1,
    valuebackgroundlinestyle = "dotted",
    valuebackgroundlinestyles = { "dashed", "dotted", "dashed" },
  })
  assert_match(hist:to_svg(), 'class="hist%-value%-background"[^>]*stroke%-dasharray="6 4"')
  local hstyle = hist:to_scene().series[1]
  assert_equal(hstyle.valuebackgroundlinestyle, "dotted")
  assert_equal(hstyle.valuebackgroundlinestyles[2], "dotted")

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_bar({ 0, 1, 2 }, { 3, 4, 5 }, {
    show_values = true, valuebackgroundcolor = "#ffffff",
    valuebackgroundedgecolor = "#000000", valuebackgroundedgewidth = 1,
    valuebackgroundlinestyle = "dashed",
    valuebackgroundlinestyles = { "dashed", "dotted", "dashed" },
  })
  assert_match(polar:to_svg(), 'class="polar%-bar%-value%-background"[^>]*stroke%-dasharray="6 4"')
  local pstyle = polar:to_scene().polar.series[1]
  assert_equal(pstyle.valuebackgroundlinestyle, "dashed")
  assert_equal(pstyle.valuebackgroundlinestyles[2], "dotted")

  assert_error("one entry per bin", function()
    local f = plt.figure(); f:hist({1,2,3},{ bins = 3, show_values = true,
      valuebackgroundlinestyles = { "dashed" } })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    local f = plt.figure(); f:hist({1,2,3},{ show_values = true,
      valuebackgroundlinestyle = "bad" })
  end)
  assert_error("one entry per bar", function()
    local f = plt.figure(); f:polar_bar({0,1},{1,2},{ show_values = true,
      valuebackgroundlinestyles = { "dashed" } })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    local f = plt.figure(); f:polar_bar({0,1},{1,2},{ show_values = true,
      valuebackgroundlinestyles = { "bad", "solid" } })
  end)
end)
