local plt = require("luaplotlib")

local function heat_fig()
  local fig = plt.figure()
  fig:imshow({ { 0, 1 }, { 2, 3 } }, {
    vmin = 0, vmax = 3, colorbar = true, colorbar_label = "value",
    colorbar_tick_values = { 0, 1.5, 3 },
  })
  return fig
end

test("colorbar accepts tick formats", function()
  local fig = heat_fig()
  fig:colorbar_style({ tickformat = "%.2f" })
  assert_contains(fig:to_svg(), '>1.50</text>')
  local fn = heat_fig()
  fn:colorbar_style({
    tickformat = function(value) return "v=" .. tostring(value) end,
  })
  assert_contains(fn:to_svg(), '>v=1.5</text>')
  assert_equal(fig:to_scene().colorbar_style.tickformat, "%.2f")
  assert_error("must be a format string", function()
    fig:colorbar_style({ tickformat = 42 })
  end)
end)

test("colorbar accepts tick and title weights", function()
  local fig = heat_fig()
  fig:colorbar_style({ tickweight = "bold", titleweight = "bold" })
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-label"[^>]*font%-weight="bold"')
  assert_match(svg, 'class="colorbar%-title"[^>]*font%-weight="bold"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.tickweight, "bold")
  assert_equal(style.titleweight, "bold")
  assert_error("tickweight must be", function()
    fig:colorbar_style({ tickweight = "heavy" })
  end)
  assert_error("titleweight must be", function()
    fig:colorbar_style({ titleweight = "heavy" })
  end)
end)

test("colorbar accepts tick rotation and frame opacity", function()
  local fig = heat_fig()
  fig:colorbar_style({ tickrotation = -20, framealpha = 0.5 })
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-label"[^>]*transform="rotate%([%-]20 ')
  assert_match(svg, 'class="colorbar%-frame"[^>]*stroke%-opacity="0.5"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.tickrotation, -20)
  assert_equal(style.framealpha, 0.5)
  assert_error("tickrotation must be a number", function()
    fig:colorbar_style({ tickrotation = "x" })
  end)
  assert_error("framealpha must be <= 1", function()
    fig:colorbar_style({ framealpha = 2 })
  end)
end)
