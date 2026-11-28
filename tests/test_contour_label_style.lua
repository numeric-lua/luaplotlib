local plt = require("luaplotlib")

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
  assert_match(svg, 'class="contour%-label"[^>]*font%-size="14" fill="#ff0000">0.50</text>')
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
