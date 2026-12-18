local plt = require("luaplotlib")

test("legend title and label boxes accept dashed outlines", function()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 2, 3 }, { label = "first" })
  fig:plot({ 1, 2 }, { 3, 2 }, { label = "second" })
  fig:legend({
    title = "Series",
    title_backgroundcolor = "#ffffff",
    title_backgroundedgecolor = "#000000", title_backgroundedgewidth = 1,
    title_backgroundlinestyle = "dashed",
    labelbackgroundcolor = "#ffffff",
    labelbackgroundedgecolor = "#000000", labelbackgroundedgewidth = 1,
    labelbackgroundlinestyle = "dotted",
    labelbackgroundlinestyles = { "dashed", "dotted" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="legend%-title%-background"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="legend%-label%-background"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="legend%-label%-background"[^>]*stroke%-dasharray="2 3"')
  local style = fig:to_scene().legend_style
  assert_equal(style.title_backgroundlinestyle, "dashed")
  assert_equal(style.labelbackgroundlinestyle, "dotted")
  assert_equal(style.labelbackgroundlinestyles[2], "dotted")
  assert_error("must be solid, dashed, or dotted", function()
    local f = plt.figure(); f:plot({1,2},{2,3},{label="l"})
    f:legend({ title = "t", title_backgroundlinestyle = "bad" })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    local f = plt.figure(); f:plot({1,2},{2,3},{label="l"})
    f:legend({ labelbackgroundlinestyle = "bad" })
  end)
  assert_error("one entry per label", function()
    local f = plt.figure(); f:plot({1,2},{2,3},{label="l"})
    f:legend({ labelbackgroundlinestyles = { "dashed", "dotted" } })
  end)
end)

test("polar legend title and label boxes accept dashed outlines", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar({ 0, 1 }, { 2, 3 }, { label = "line" })
  fig:legend({
    title = "Series",
    title_backgroundcolor = "#ffffff",
    title_backgroundedgecolor = "#000000", title_backgroundedgewidth = 1,
    title_backgroundlinestyle = "dashed",
    labelbackgroundcolor = "#ffffff",
    labelbackgroundedgecolor = "#000000", labelbackgroundedgewidth = 1,
    labelbackgroundlinestyle = "dotted",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="legend%-title%-background"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="legend%-label%-background"[^>]*stroke%-dasharray="2 3"')
  local style = fig:to_scene().polar.legend
  assert_equal(style.title_backgroundlinestyle, "dashed")
  assert_equal(style.labelbackgroundlinestyle, "dotted")
end)

test("colorbar tick and title boxes accept dashed outlines", function()
  local fig = plt.figure()
  fig:imshow({ { 1, 2 }, { 3, 4 } }, {
    colorbar = true, colorbar_label = "value",
    colorbar_tick_values = { 1, 2.5, 4 },
  })
  fig:colorbar_style({
    titlebackgroundcolor = "#ffffff",
    titlebackgroundedgecolor = "#000000", titlebackgroundedgewidth = 1,
    titlebackgroundlinestyle = "dotted",
    tickbackgroundcolor = "#ffffff",
    tickbackgroundedgecolor = "#000000", tickbackgroundedgewidth = 1,
    tickbackgroundlinestyle = "dashed",
    tickbackgroundlinestyles = { "dashed", "dotted", "dashed" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-title%-background"[^>]*stroke%-dasharray="2 3"')
  assert_match(svg, 'class="colorbar%-label%-background"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="colorbar%-label%-background"[^>]*stroke%-dasharray="2 3"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.titlebackgroundlinestyle, "dotted")
  assert_equal(style.tickbackgroundlinestyle, "dashed")
  assert_equal(style.tickbackgroundlinestyles[2], "dotted")
  assert_error("must be solid, dashed, or dotted", function()
    local f = plt.figure(); f:imshow({ { 1, 2 }, { 3, 4 } })
    f:colorbar_style({ titlebackgroundlinestyle = "bad" })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    local f = plt.figure(); f:imshow({ { 1, 2 }, { 3, 4 } })
    f:colorbar_style({ tickbackgroundlinestyle = "bad" })
  end)
  assert_error("one entry per tick", function()
    local f = plt.figure()
    f:imshow({ { 1, 2 }, { 3, 4 } }, {
      colorbar_tick_values = { 1, 2.5, 4 } })
    f:colorbar_style({ tickbackgroundlinestyles = { "dashed" } })
    f:to_svg()
  end)
end)
