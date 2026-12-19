local plt = require("luaplotlib")

test("legend title and label boxes accept outline line joins", function()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 2, 3 }, { label = "first" })
  fig:plot({ 1, 2 }, { 3, 2 }, { label = "second" })
  fig:legend({
    title = "Series",
    title_backgroundcolor = "#ffffff",
    title_backgroundedgecolor = "#000000", title_backgroundedgewidth = 1,
    title_backgroundlinejoin = "round",
    labelbackgroundcolor = "#ffffff",
    labelbackgroundedgecolor = "#000000", labelbackgroundedgewidth = 1,
    labelbackgroundlinejoin = "bevel",
    labelbackgroundlinejoins = { "round", "bevel" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="legend%-title%-background"[^>]*stroke%-linejoin="round"')
  assert_match(svg, 'class="legend%-label%-background"[^>]*stroke%-linejoin="round"')
  assert_match(svg, 'class="legend%-label%-background"[^>]*stroke%-linejoin="bevel"')
  local style = fig:to_scene().legend_style
  assert_equal(style.title_backgroundlinejoin, "round")
  assert_equal(style.labelbackgroundlinejoin, "bevel")
  assert_equal(style.labelbackgroundlinejoins[2], "bevel")
  assert_error("must be miter, round, or bevel", function()
    local f = plt.figure(); f:plot({1,2},{2,3},{label="l"})
    f:legend({ title = "t", title_backgroundlinejoin = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    local f = plt.figure(); f:plot({1,2},{2,3},{label="l"})
    f:legend({ labelbackgroundlinejoin = "bad" })
  end)
  assert_error("one entry per label", function()
    local f = plt.figure(); f:plot({1,2},{2,3},{label="l"})
    f:legend({ labelbackgroundlinejoins = { "round", "bevel" } })
  end)
end)

test("colorbar tick and title boxes accept outline line joins", function()
  local fig = plt.figure()
  fig:imshow({ { 1, 2 }, { 3, 4 } }, {
    colorbar = true, colorbar_label = "value",
    colorbar_tick_values = { 1, 2.5, 4 },
  })
  fig:colorbar_style({
    titlebackgroundcolor = "#ffffff",
    titlebackgroundedgecolor = "#000000", titlebackgroundedgewidth = 1,
    titlebackgroundlinejoin = "round",
    tickbackgroundcolor = "#ffffff",
    tickbackgroundedgecolor = "#000000", tickbackgroundedgewidth = 1,
    tickbackgroundlinejoin = "bevel",
    tickbackgroundlinejoins = { "round", "bevel", "round" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-title%-background"[^>]*stroke%-linejoin="round"')
  assert_match(svg, 'class="colorbar%-label%-background"[^>]*stroke%-linejoin="round"')
  assert_match(svg, 'class="colorbar%-label%-background"[^>]*stroke%-linejoin="bevel"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.titlebackgroundlinejoin, "round")
  assert_equal(style.tickbackgroundlinejoin, "bevel")
  assert_equal(style.tickbackgroundlinejoins[2], "bevel")
  assert_error("must be miter, round, or bevel", function()
    local f = plt.figure(); f:imshow({ { 1, 2 }, { 3, 4 } })
    f:colorbar_style({ titlebackgroundlinejoin = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    local f = plt.figure(); f:imshow({ { 1, 2 }, { 3, 4 } })
    f:colorbar_style({ tickbackgroundlinejoin = "bad" })
  end)
  assert_error("one entry per tick", function()
    local f = plt.figure()
    f:imshow({ { 1, 2 }, { 3, 4 } }, {
      colorbar_tick_values = { 1, 2.5, 4 } })
    f:colorbar_style({ tickbackgroundlinejoins = { "round" } })
    f:to_svg()
  end)
end)
