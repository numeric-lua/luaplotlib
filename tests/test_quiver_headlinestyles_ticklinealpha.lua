local plt = require("luaplotlib")

test("quiver arrowhead outlines accept line styles", function()
  local fig = plt.figure()
  fig:quiver({ 1, 2, 3 }, { 1, 1, 1 }, { 0.5, 1, 0.5 }, { 0.2, -0.3, 0.4 }, {
    headedgecolor = "#000000", headedgewidth = 1,
    headlinestyle = "dashed",
    headlinestyles = { "dashed", "dotted", "none" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="quiver%-head"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="quiver%-head"[^>]*stroke%-dasharray="2 3"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.headlinestyle, "dashed")
  assert_equal(style.headlinestyles[2], "dotted")
  assert_error("must be one of solid, dashed, dotted, or none", function()
    plt.figure():quiver({1},{1},{1},{1},{ headlinestyle = "bad" })
  end)
  assert_error("must match the number of vectors", function()
    plt.figure():quiver({1,2},{1,1},{1,1},{1,1},{ headlinestyles = { "dashed" } })
  end)
end)

test("polar quiver arrowhead outlines accept line styles", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_quiver({ 0, 1 }, { 1, 2 }, { 0.5, 1 }, { 0.2, -0.3 }, {
    headedgecolor = "#000000", headlinestyle = "dotted",
    headlinestyles = { "dashed", "dotted" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-quiver%-head"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="polar%-quiver%-head"[^>]*stroke%-dasharray="2 3"')
  local style = fig:to_scene().polar.series[1].style
  assert_equal(style.headlinestyle, "dotted")
  assert_equal(style.headlinestyles[1], "dashed")
  assert_error("must match the number of vectors", function()
    plt.figure():polar_quiver({0,1},{1,1},{1,1},{1,1},{ headlinestyles = { "dashed" } })
  end)
end)

test("colorbar tick lines accept independent line alpha", function()
  local fig = plt.figure()
  fig:imshow({ { 1, 2 }, { 3, 4 } }, {
    colorbar = true, colorbar_tick_values = { 1, 2.5, 4 },
  })
  fig:colorbar_style({
    tickalpha = 0.7, ticklinealpha = 0.4,
    ticklinealphas = { 0.2, 0.5, 0.8 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-tick"[^>]*stroke%-opacity="0.2"')
  assert_match(svg, 'class="colorbar%-tick"[^>]*stroke%-opacity="0.5"')
  assert_match(svg, 'class="colorbar%-label"[^>]*fill%-opacity="0.7"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.ticklinealpha, 0.4)
  assert_equal(style.ticklinealphas[2], 0.5)
  assert_error("must be <= 1", function()
    plt.figure():colorbar_style({ ticklinealpha = 2 })
  end)
  assert_error("must be <= 1", function()
    plt.figure():colorbar_style({ ticklinealphas = { 0.5, 2 } })
  end)
  assert_error("must have one entry per tick", function()
    local f = plt.figure()
    f:imshow({ { 1, 2 }, { 3, 4 } }, {
      colorbar = true, colorbar_tick_values = { 1, 2.5, 4 } })
    f:colorbar_style({ ticklinealphas = { 0.5 } })
    f:to_svg()
  end)
end)
