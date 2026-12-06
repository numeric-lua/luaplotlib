local plt = require("luaplotlib")

local function colorbar_fig()
  local fig = plt.figure()
  fig:imshow({ { 0, 1 }, { 1, 0 } }, {
    colorbar = true, colorbar_label = "value",
  })
  return fig
end

test("colorbar ticks accept italic style and opacity", function()
  local fig = colorbar_fig()
  fig:colorbar_style({ tickfontstyle = "italic", tickalpha = 0.6 })
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-label"[^>]*font%-style="italic"')
  assert_match(svg, 'class="colorbar%-label"[^>]*fill%-opacity="0.6"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.tickfontstyle, "italic")
  assert_equal(style.tickalpha, 0.6)
  assert_error("tickfontstyle must be", function()
    fig:colorbar_style({ tickfontstyle = "oblique" })
  end)
  assert_error("tickalpha must be <= 1", function()
    fig:colorbar_style({ tickalpha = 2 })
  end)
end)

test("colorbar title accepts italic style and opacity", function()
  local fig = colorbar_fig()
  fig:colorbar_style({ titlefontstyle = "italic", titlealpha = 0.7 })
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-title"[^>]*font%-style="italic"')
  assert_match(svg, 'class="colorbar%-title"[^>]*fill%-opacity="0.7"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.titlefontstyle, "italic")
  assert_equal(style.titlealpha, 0.7)
  assert_error("titlefontstyle must be", function()
    fig:colorbar_style({ titlefontstyle = "oblique" })
  end)
  assert_error("titlealpha must be <= 1", function()
    fig:colorbar_style({ titlealpha = 2 })
  end)
end)

test("colorbar frame accepts line styles", function()
  local fig = colorbar_fig()
  fig:colorbar_style({ framelinestyle = "dashed" })
  assert_match(fig:to_svg(),
    'class="colorbar%-frame"[^>]*stroke%-dasharray="6 4"')
  assert_equal(fig:to_scene().colorbar_style.framelinestyle, "dashed")
  fig:colorbar_style({ framelinestyle = "dotted" })
  assert_match(fig:to_svg(),
    'class="colorbar%-frame"[^>]*stroke%-dasharray="2 3"')
  assert_error("must be solid", function()
    fig:colorbar_style({ framelinestyle = "wavy" })
  end)
end)
