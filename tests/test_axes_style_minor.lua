local plt = require("luaplotlib")

local function fig_axes()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 1, 2 })
  fig:minorticks(true)
  return fig
end

test("axes_style accepts minor tick color, width, and length", function()
  local fig = fig_axes()
  fig:axes_style({
    minortickcolor = "#ff0000", minortickwidth = 2,
    minorticklength = 9,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="minor%-tick%-mark"[^>]*stroke="#ff0000" stroke%-width="2"')
  local x1, y1, x2, y2 = svg:match('class="minor%-tick%-mark" x1="([^"]*)" y1="([^"]*)" x2="([^"]*)" y2="([^"]*)"')
  local length = math.abs(tonumber(y2) - tonumber(y1))
  assert_equal(length, 9)
  local style = fig:to_scene().axes_style
  assert_equal(style.minortickcolor, "#ff0000")
  assert_equal(style.minortickwidth, 2)
  assert_equal(style.minorticklength, 9)
  assert_error("minortickcolor must be a", function()
    fig:axes_style({ minortickcolor = "123" })
  end)
  assert_error("minortickwidth must be >= 0", function()
    fig:axes_style({ minortickwidth = -1 })
  end)
  assert_error("minorticklength must be >= 0", function()
    fig:axes_style({ minorticklength = -1 })
  end)
end)

test("axes_style accepts spine line styles", function()
  local fig = fig_axes()
  fig:axes_style({ spinelinstyles = "dashed" })
  assert_match(fig:to_svg(), 'class="spine"[^>]*stroke%-dasharray="6 4"')
  assert_equal(fig:to_scene().axes_style.spinelinstyles, "dashed")
  assert_error("spinelinstyles must be solid", function()
    fig:axes_style({ spinelinstyles = "wavy" })
  end)
end)

test("axes_style accepts tick label padding", function()
  local base = fig_axes()
  local padded = fig_axes()
  padded:axes_style({ ticklabelpad = 8 })
  local function label_y(fig)
    return tonumber(fig:to_svg():match('class="tick%-label" x="[^"]*" y="([%d%.%-]+)"'))
  end
  assert_equal(label_y(padded) - label_y(base), 8)
  assert_equal(padded:to_scene().axes_style.ticklabelpad, 8)
  assert_error("ticklabelpad must be >= 0", function()
    padded:axes_style({ ticklabelpad = -1 })
  end)
end)
