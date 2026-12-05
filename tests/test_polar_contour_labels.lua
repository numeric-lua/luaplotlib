local plt = require("luaplotlib")

local function contour_fig(opts)
  local fig = plt.figure({ width = 480, height = 480 })
  local options = { labels = true, levels = 2 }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:polar_contour({ { 0, 1, 0 }, { 1, 2, 1 }, { 0, 1, 0 } }, options)
  return fig
end

test("polar contour labels accept typography and format", function()
  local fig = contour_fig({
    label_fontsize = 13, label_color = "#ff0000",
    label_format = "%.2f", label_weight = "bold",
    label_halo_color = "#fef3c7",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-contour%-label"[^>]*font%-size="13" fill="#ff0000"')
  assert_match(svg, 'class="polar%-contour%-label"[^>]*stroke="#fef3c7"')
  assert_match(svg, 'class="polar%-contour%-label"[^>]*font%-weight="bold"')
  assert_contains(svg, '>0.67</text>')
  local contour = fig:to_scene().polar.contours[1]
  assert_equal(contour.label_fontsize, 13)
  assert_equal(contour.label_color, "#ff0000")
  assert_equal(contour.label_format, "%.2f")
  assert_equal(contour.label_weight, "bold")
  assert_equal(contour.label_halo_color, "#fef3c7")
  assert_error("label_fontsize must be >= 0.1", function()
    contour_fig({ label_fontsize = 0 })
  end)
  assert_error("label_color must be a", function()
    contour_fig({ label_color = "123" })
  end)
  assert_error("label_weight must be", function()
    contour_fig({ label_weight = "heavy" })
  end)
  assert_error("label_halo_color must be a", function()
    contour_fig({ label_halo_color = "123" })
  end)
end)
