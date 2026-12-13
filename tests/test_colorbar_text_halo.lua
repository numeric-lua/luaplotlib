local plt = require("luaplotlib")

local function colorbar_fig(opts)
  local fig = plt.figure()
  fig:scatter({ 1, 2, 3 }, { 2, 3, 4 }, {
    c = { 1, 2, 3 }, colorbar = true, colorbar_label = "signal",
  })
  fig:colorbar_style(opts or {})
  return fig
end

test("colorbar ticks and titles accept text halos", function()
  local fig = colorbar_fig({
    tickhalocolor = "#f8fafc", tickhalowidth = 3,
    titlehalocolor = "#0f172a", titlehalowidth = 4, haloalpha = 0.8,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-title"[^>]*paint%-order="stroke" stroke="#0f172a" stroke%-width="4" stroke%-opacity="0.8"')
  assert_match(svg, 'class="colorbar%-label"[^>]*paint%-order="stroke" stroke="#f8fafc" stroke%-width="3" stroke%-opacity="0.8"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.tickhalocolor, "#f8fafc")
  assert_equal(style.tickhalowidth, 3)
  assert_equal(style.titlehalocolor, "#0f172a")
  assert_equal(style.titlehalowidth, 4)
  assert_equal(style.haloalpha, 0.8)
  assert_error("tickhalocolor must be a", function()
    colorbar_fig({ tickhalocolor = "123" })
  end)
  assert_error("titlehalocolor must be a", function()
    colorbar_fig({ titlehalocolor = "123" })
  end)
  assert_error("must be >= 0", function()
    colorbar_fig({ tickhalowidth = -1 })
  end)
  assert_error("must be >= 0", function()
    colorbar_fig({ titlehalowidth = -1 })
  end)
  assert_error("must be <= 1", function()
    colorbar_fig({ haloalpha = 2 })
  end)
end)

test("polar colorbar labels share halo options", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_heatmap({ { 1, 2 }, { 3, 4 } }, {
    colorbar = true, colorbar_label = "level",
  })
  fig:colorbar_style({ tickhalocolor = "#ecfdf5", tickhalowidth = 2,
    titlehalocolor = "#047857", titlehalowidth = 3 })
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-title"[^>]*stroke="#047857" stroke%-width="3"')
  assert_match(svg, 'class="colorbar%-label"[^>]*stroke="#ecfdf5" stroke%-width="2"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.tickhalocolor, "#ecfdf5")
  assert_equal(style.titlehalocolor, "#047857")
end)
