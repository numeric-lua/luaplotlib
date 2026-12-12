local plt = require("luaplotlib")

local function colorbar_fig(opts)
  local fig = plt.figure()
  fig:scatter({ 1, 2, 3 }, { 2, 3, 4 }, {
    c = { 1, 2, 3 }, colorbar = true, colorbar_label = "signal",
  })
  fig:colorbar_style(opts or {})
  return fig
end

test("colorbar tick labels accept styled background boxes", function()
  local fig = colorbar_fig({
    tickbackgroundcolor = "#fff7ed", tickbackgroundalpha = 0.8,
    tickbackgroundpad = 4, tickbackgroundcorner = 5,
    tickbackgroundedgecolor = "#c2410c", tickbackgroundedgewidth = 2,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-label%-background"[^>]*rx="5" fill="#fff7ed" fill%-opacity="0.8" stroke="#c2410c" stroke%-width="2"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.tickbackgroundcolor, "#fff7ed")
  assert_equal(style.tickbackgroundalpha, 0.8)
  assert_equal(style.tickbackgroundpad, 4)
  assert_equal(style.tickbackgroundcorner, 5)
  assert_equal(style.tickbackgroundedgecolor, "#c2410c")
  assert_equal(style.tickbackgroundedgewidth, 2)
  assert_error("tickbackgroundcolor must be a", function()
    colorbar_fig({ tickbackgroundcolor = "123" })
  end)
  assert_error("must be <= 1", function()
    colorbar_fig({ tickbackgroundalpha = 2 })
  end)
  assert_error("must be >= 0", function()
    colorbar_fig({ tickbackgroundpad = -1 })
  end)
  assert_error("must be >= 0", function()
    colorbar_fig({ tickbackgroundcorner = -1 })
  end)
  assert_error("tickbackgroundedgecolor must be a", function()
    colorbar_fig({ tickbackgroundedgecolor = "123" })
  end)
  assert_error("must be >= 0", function()
    colorbar_fig({ tickbackgroundedgewidth = -1 })
  end)
end)

test("polar colorbar tick labels share the background options", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_heatmap({ { 1, 2 }, { 3, 4 } }, {
    colorbar = true, colorbar_label = "level",
  })
  fig:colorbar_style({
    tickbackgroundcolor = "#ecfdf5", tickbackgroundcorner = 4,
    tickbackgroundedgecolor = "#047857",
  })
  assert_match(fig:to_svg(), 'class="colorbar%-label%-background"[^>]*rx="4" fill="#ecfdf5"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.tickbackgroundcolor, "#ecfdf5")
  assert_equal(style.tickbackgroundcorner, 4)
  assert_equal(style.tickbackgroundedgecolor, "#047857")
end)
