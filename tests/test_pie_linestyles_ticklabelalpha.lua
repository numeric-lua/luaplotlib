local plt = require("luaplotlib")

test("pie slice outlines accept line styles and arrays", function()
  local fig = plt.figure()
  fig:pie({ 2, 3, 5 }, {
    linestyle = "dashed",
    linestyles = { "solid", "dashed", "dotted" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="pie%-slice"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="pie%-slice"[^>]*stroke%-dasharray="2 3"')
  local pie = fig:to_scene().pie
  assert_equal(pie.linestyle, "dashed")
  assert_equal(pie.linestyles[3], "dotted")
  assert_error("must be solid, dashed, or dotted", function()
    plt.figure():pie({1,2},{ linestyle = "bad" })
  end)
  assert_error("must have one entry per slice", function()
    plt.figure():pie({1,2},{ linestyles = { "dashed" } })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    plt.figure():pie({1,2},{ linestyles = { "solid", "bad" } })
  end)
end)

test("pie shadow outlines accept line styles and arrays", function()
  local fig = plt.figure()
  fig:pie({ 2, 3, 5 }, {
    shadow = true,
    shadow_edgecolor = "#000000", shadow_edgewidth = 1,
    shadow_linestyle = "dotted",
    shadow_linestyles = { "dashed", "dotted", "solid" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="pie%-shadow"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="pie%-shadow"[^>]*stroke%-dasharray="2 3"')
  local pie = fig:to_scene().pie
  assert_equal(pie.shadow_linestyle, "dotted")
  assert_equal(pie.shadow_linestyles[1], "dashed")
  assert_error("must be solid, dashed, or dotted", function()
    plt.figure():pie({1,2},{ shadow_linestyle = "bad" })
  end)
  assert_error("must have one entry per slice", function()
    plt.figure():pie({1,2},{ shadow_linestyles = { "dashed" } })
  end)
end)

test("colorbar tick labels accept independent label alpha", function()
  local fig = plt.figure()
  fig:imshow({ { 1, 2 }, { 3, 4 } }, {
    colorbar = true, colorbar_tick_values = { 1, 2.5, 4 },
  })
  fig:colorbar_style({
    tickalpha = 0.7, ticklinealpha = 0.9,
    ticklabelalpha = 0.4,
    ticklabelalphas = { 0.2, 0.5, 0.8 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-label"[^>]*fill%-opacity="0.2"')
  assert_match(svg, 'class="colorbar%-label"[^>]*fill%-opacity="0.5"')
  assert_match(svg, 'class="colorbar%-tick"[^>]*stroke%-opacity="0.9"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.ticklabelalpha, 0.4)
  assert_equal(style.ticklabelalphas[2], 0.5)
  assert_error("must be <= 1", function()
    plt.figure():colorbar_style({ ticklabelalpha = 2 })
  end)
  assert_error("must be <= 1", function()
    plt.figure():colorbar_style({ ticklabelalphas = { 0.5, 2 } })
  end)
  assert_error("must have one entry per tick", function()
    local f = plt.figure()
    f:imshow({ { 1, 2 }, { 3, 4 } }, {
      colorbar = true, colorbar_tick_values = { 1, 2.5, 4 } })
    f:colorbar_style({ ticklabelalphas = { 0.5 } })
    f:to_svg()
  end)
end)
