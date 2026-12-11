local plt = require("luaplotlib")

local function colorbar_fig(opts)
  local fig = plt.figure()
  fig:scatter({ 1, 2, 3 }, { 2, 3, 4 }, {
    c = { 1, 2, 3 }, colorbar = true, colorbar_label = "signal",
  })
  fig:colorbar_style(opts or {})
  return fig
end

test("colorbar titles accept a styled background box", function()
  local fig = colorbar_fig({
    titlebackgroundcolor = "#fff7ed", titlebackgroundalpha = 0.8,
    titlebackgroundpad = 4, titlebackgroundcorner = 5,
    titlebackgroundedgecolor = "#c2410c", titlebackgroundedgewidth = 2,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-title%-background"[^>]*rx="5" fill="#fff7ed" fill%-opacity="0.8" transform="rotate%([%-]90 ')
  assert_match(svg, 'class="colorbar%-title%-background"[^>]*stroke="#c2410c" stroke%-width="2"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.titlebackgroundcolor, "#fff7ed")
  assert_equal(style.titlebackgroundalpha, 0.8)
  assert_equal(style.titlebackgroundpad, 4)
  assert_equal(style.titlebackgroundcorner, 5)
  assert_equal(style.titlebackgroundedgecolor, "#c2410c")
  assert_equal(style.titlebackgroundedgewidth, 2)
  assert_error("titlebackgroundcolor must be a", function()
    colorbar_fig({ titlebackgroundcolor = "123" })
  end)
  assert_error("must be <= 1", function()
    colorbar_fig({ titlebackgroundalpha = 2 })
  end)
  assert_error("must be >= 0", function()
    colorbar_fig({ titlebackgroundpad = -1 })
  end)
  assert_error("must be >= 0", function()
    colorbar_fig({ titlebackgroundcorner = -1 })
  end)
  assert_error("titlebackgroundedgecolor must be a", function()
    colorbar_fig({ titlebackgroundedgecolor = "123" })
  end)
  assert_error("must be >= 0", function()
    colorbar_fig({ titlebackgroundedgewidth = -1 })
  end)
end)

test("polar colorbar titles share the background options", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_heatmap({ { 1, 2 }, { 3, 4 } }, {
    colorbar = true, colorbar_label = "level",
  })
  fig:colorbar_style({
    titlebackgroundcolor = "#ecfdf5", titlebackgroundcorner = 4,
    titlebackgroundedgecolor = "#047857",
  })
  assert_match(fig:to_svg(), 'class="colorbar%-title%-background"[^>]*rx="4" fill="#ecfdf5"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.titlebackgroundcolor, "#ecfdf5")
  assert_equal(style.titlebackgroundcorner, 4)
  assert_equal(style.titlebackgroundedgecolor, "#047857")
end)
