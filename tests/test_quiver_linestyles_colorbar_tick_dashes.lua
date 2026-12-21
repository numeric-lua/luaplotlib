local plt = require("luaplotlib")

test("quiver shafts accept line styles and per-vector arrays", function()
  local fig = plt.figure()
  fig:quiver({ 1, 2, 3 }, { 1, 1, 1 }, { 0.5, 1, 0.5 }, { 0.2, -0.3, 0.4 }, {
    linestyle = "dashed",
    linestyles = { "dashed", "dotted", "none" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="quiver%-shaft"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="quiver%-shaft"[^>]*stroke%-dasharray="2 3"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.linestyle, "dashed")
  assert_equal(style.linestyles[2], "dotted")
  assert_error("must be one of solid, dashed, dotted, or none", function()
    plt.figure():quiver({1},{1},{1},{1},{ linestyle = "bad" })
  end)
  assert_error("must match the number of vectors", function()
    plt.figure():quiver({1,2},{1,1},{1,1},{1,1},{ linestyles = { "dashed" } })
  end)
end)

test("polar quiver shafts accept line styles and per-vector arrays", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_quiver({ 0, 1 }, { 1, 2 }, { 0.5, 1 }, { 0.2, -0.3 }, {
    linestyle = "dotted",
    linestyles = { "dashed", "dotted" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-quiver%-shaft"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="polar%-quiver%-shaft"[^>]*stroke%-dasharray="2 3"')
  local style = fig:to_scene().polar.series[1].style
  assert_equal(style.linestyle, "dotted")
  assert_equal(style.linestyles[1], "dashed")
  assert_error("must match the number of vectors", function()
    plt.figure():polar_quiver({0,1},{1,1},{1,1},{1,1},{ linestyles = { "dashed" } })
  end)
end)

test("colorbar tick lines accept dash styles", function()
  local fig = plt.figure()
  fig:imshow({ { 1, 2 }, { 3, 4 } }, {
    colorbar = true, colorbar_tick_values = { 1, 2.5, 4 },
  })
  fig:colorbar_style({
    ticklinestyle = "dotted",
    ticklinestyles = { "dashed", "dotted", "solid" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-tick"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="colorbar%-tick"[^>]*stroke%-dasharray="2 3"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.ticklinestyle, "dotted")
  assert_equal(style.ticklinestyles[1], "dashed")
  assert_error("must be solid, dashed, or dotted", function()
    plt.figure():colorbar_style({ ticklinestyle = "bad" })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    plt.figure():colorbar_style({ ticklinestyles = { "solid", "bad" } })
  end)
  assert_error("must have one entry per tick", function()
    local f = plt.figure()
    f:imshow({ { 1, 2 }, { 3, 4 } }, {
      colorbar = true, colorbar_tick_values = { 1, 2.5, 4 } })
    f:colorbar_style({ ticklinestyles = { "solid" } })
    f:to_svg()
  end)
end)
