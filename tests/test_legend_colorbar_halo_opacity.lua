local plt = require("luaplotlib")

test("legend label-box outlines and title halo accept opacity", function()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 2, 3 }, { label = "line" })
  fig:scatter({ 1, 2 }, { 3, 2 }, { label = "points" })
  fig:legend({
    title = "series",
    titlehalocolor = "#ffffff", titlehalowidth = 2, titlehaloalpha = 0.6,
    labelbackgroundcolor = "#ffffff",
    labelbackgroundedgecolor = "#000000",
    labelbackgroundedgewidth = 2,
    labelbackgroundedgealpha = 0.8,
    labelbackgroundedgealphas = { 0.4, 0.9 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="legend%-label%-background"[^>]*stroke="#000000" stroke%-width="2" stroke%-opacity="0.4"')
  assert_match(svg, 'class="legend%-label%-background"[^>]*stroke="#000000" stroke%-width="2" stroke%-opacity="0.9"')
  assert_match(svg, 'class="legend%-title"[^>]*stroke="#ffffff" stroke%-width="2" stroke%-opacity="0.6"')
  local style = fig:to_scene().legend_style
  assert_equal(style.labelbackgroundedgealpha, 0.8)
  assert_equal(style.labelbackgroundedgealphas[2], 0.9)
  assert_equal(style.titlehaloalpha, 0.6)
  assert_error("one entry per label", function()
    local f = plt.figure()
    f:plot({1,2},{2,3},{label="a"})
    f:plot({1,2},{3,2},{label="b"})
    f:legend({ labelbackgroundedgealphas = { 0.5 } })
  end)
  assert_error("must be <= 1", function()
    local f = plt.figure(); f:plot({1,2},{2,3},{label="l"})
    f:legend({ labelbackgroundedgealpha = 2 })
  end)
  assert_error("must be <= 1", function()
    local f = plt.figure(); f:plot({1,2},{2,3},{label="l"})
    f:legend({ titlehaloalpha = 2 })
  end)
end)

test("colorbar title and tick halos accept opacity overrides", function()
  local fig = plt.figure()
  fig:scatter({ 1, 2, 3 }, { 2, 3, 4 }, {
    c = { 1, 2, 3 }, colorbar = true, colorbar_label = "signal",
  })
  fig:colorbar_style({
    titlehalocolor = "#ffffff", titlehalowidth = 2,
    titlehaloalpha = 0.7,
    tickhalocolor = "#000000", tickhalowidth = 1.5,
    tickhaloalpha = 0.5,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-title"[^>]*stroke="#ffffff" stroke%-width="2" stroke%-opacity="0.7"')
  assert_match(svg, 'class="colorbar%-label"[^>]*stroke="#000000" stroke%-width="1.5" stroke%-opacity="0.5"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.titlehaloalpha, 0.7)
  assert_equal(style.tickhaloalpha, 0.5)
  assert_error("must be <= 1", function()
    local f = plt.figure()
    f:scatter({1},{1},{c={1},colorbar=true})
    f:colorbar_style({ titlehaloalpha = 2 })
  end)
  assert_error("must be <= 1", function()
    local f = plt.figure()
    f:scatter({1},{1},{c={1},colorbar=true})
    f:colorbar_style({ tickhaloalpha = 2 })
  end)
end)
