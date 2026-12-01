local plt = require("luaplotlib")

local function fig_with_bar()
  local fig = plt.figure()
  fig:scatter({ 1, 2, 3 }, { 1, 2, 3 }, {
    c = { 0, 1, 2 }, colorbar = true, colorbar_label = "value",
  })
  return fig
end

test("colorbar_style accepts frame color and width", function()
  local fig = fig_with_bar()
  fig:colorbar_style({ framecolor = "#ff0000", framelinewidth = 3 })
  assert_match(fig:to_svg(), 'class="colorbar%-frame"[^>]*stroke="#ff0000" stroke%-width="3"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.framecolor, "#ff0000")
  assert_equal(style.framelinewidth, 3)
  assert_error("framecolor must be a", function()
    fig:colorbar_style({ framecolor = "123" })
  end)
  assert_error("framelinewidth must be >= 0", function()
    fig:colorbar_style({ framelinewidth = -1 })
  end)
end)

test("colorbar_style accepts tick length and label padding", function()
  local base = fig_with_bar()
  local spaced = fig_with_bar()
  spaced:colorbar_style({ ticklength = 10, labelpad = 9 })
  local function tick_span(fig)
    local x1, x2 = fig:to_svg():gmatch('class="colorbar%-tick" x1="([%d%.%-]+)" y1="[^"]*" x2="([%d%.%-]+)"')()
    return tonumber(x2) - tonumber(x1)
  end
  assert_equal(tick_span(base), 4)
  assert_equal(tick_span(spaced), 10)
  local function label_x(fig)
    return tonumber(fig:to_svg():match('class="colorbar%-label" x="([%d%.%-]+)"'))
  end
  assert_true(label_x(spaced) > label_x(base))
  local style = spaced:to_scene().colorbar_style
  assert_equal(style.ticklength, 10)
  assert_equal(style.labelpad, 9)
  assert_error("ticklength must be >= 0", function()
    spaced:colorbar_style({ ticklength = -1 })
  end)
  assert_error("labelpad must be >= 0", function()
    spaced:colorbar_style({ labelpad = -1 })
  end)
end)

test("colorbar_style accepts title padding", function()
  local base = fig_with_bar()
  local spaced = fig_with_bar()
  spaced:colorbar_style({ titlepad = 30 })
  local function title_x(fig)
    return tonumber(fig:to_svg():match('class="colorbar%-title" x="([%d%.%-]+)"'))
  end
  assert_true(title_x(spaced) > title_x(base))
  assert_equal(spaced:to_scene().colorbar_style.titlepad, 30)
  assert_error("titlepad must be >= 0", function()
    spaced:colorbar_style({ titlepad = -1 })
  end)
end)

test("colorbar frame controls apply to polar colorbars", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_heatmap({ { 0, 1 }, { 1, 2 } }, {
    colorbar = true, colorbar_label = "value",
  })
  fig:colorbar_style({
    framecolor = "#112233", framelinewidth = 2,
    ticklength = 8, labelpad = 7, titlepad = 20,
  })
  assert_match(fig:to_svg(), 'class="colorbar%-frame"[^>]*stroke="#112233" stroke%-width="2"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.ticklength, 8)
  assert_equal(style.titlepad, 20)
end)
