local plt = require("luaplotlib")

local function contour_fig(opts)
  local fig = plt.figure()
  local options = { labels = true, levels = 2 }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:contour({ { 0, 1, 0 }, { 1, 2, 1 }, { 0, 1, 0 } }, options)
  return fig
end

test("contour labels accept rotation and weight", function()
  local fig = contour_fig({ label_rotation = -12, label_weight = "bold" })
  local svg = fig:to_svg()
  assert_match(svg, 'class="contour%-label"[^>]*font%-weight="bold"')
  assert_match(svg, 'class="contour%-label"[^>]*transform="rotate%([%-]12 ')
  local series = fig:to_scene().series[1]
  assert_equal(series.label_rotation, -12)
  assert_equal(series.label_weight, "bold")
  assert_error("label_rotation must be a number", function()
    contour_fig({ label_rotation = "x" })
  end)
  assert_error("label_weight must be", function()
    contour_fig({ label_weight = "heavy" })
  end)
end)

test("contour labels accept background boxes", function()
  local fig = contour_fig({
    label_backgroundcolor = "#fef3c7",
    label_backgroundalpha = 0.6,
    label_backgroundpad = 5,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="contour%-label%-background"[^>]*fill="#fef3c7" fill%-opacity="0.6"')
  local series = fig:to_scene().series[1]
  assert_equal(series.label_backgroundcolor, "#fef3c7")
  assert_equal(series.label_backgroundalpha, 0.6)
  assert_equal(series.label_backgroundpad, 5)
  assert_error("label_backgroundcolor must be a", function()
    contour_fig({ label_backgroundcolor = "123" })
  end)
  assert_error("label_backgroundalpha must be <= 1", function()
    contour_fig({ label_backgroundalpha = 2 })
  end)
  assert_error("label_backgroundpad must be >= 0", function()
    contour_fig({ label_backgroundpad = -1 })
  end)
end)
test("contour labels accept size, color, and format", function()
  local values = {
    { 0, 0, 0, 0 },
    { 0, 1, 1, 0 },
    { 0, 1, 1, 0 },
    { 0, 0, 0, 0 },
  }
  local fig = plt.figure()
  fig:contour(values, {
    levels = { 0.5 }, labels = true,
    label_fontsize = 14, label_color = "#ff0000",
    label_format = "%.2f",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="contour%-label"[^>]*font%-size="14" fill="#ff0000"[^>]*>0.50</text>')
  local series = fig:to_scene().series[1]
  assert_equal(series.label_fontsize, 14)
  assert_equal(series.label_color, "#ff0000")
  assert_equal(series.label_format, "%.2f")
end)

test("contour label options validate", function()
  local fig = plt.figure()
  assert_error("label_fontsize must be >= 0.1", function()
    fig:contour({ { 1, 2 }, { 3, 4 } }, { labels = true, label_fontsize = 0 })
  end)
end)
