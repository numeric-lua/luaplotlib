local plt = require("luaplotlib")

local function contour_fig(opts)
  local fig = plt.figure({ width = 480, height = 480 })
  local options = { levels = 2, labels = true }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:polar_contour({
    { 0, 0, 0, 0 },
    { 0, 1, 1, 0 },
    { 0, 1, 1, 0 },
    { 0, 0, 0, 0 },
  }, options)
  return fig
end

test("polar contour labels accept per-level colors and opacity", function()
  local fig = contour_fig({
    label_colors = { "#ff0000", "#00ff00" },
    labelalphas = { 0.3, 0.7 },
    label_halo_colors = { "#fef3c7", "#e0f2fe" },
    label_halo_widths = { 2, 4 },
    label_halo_alphas = { 0.4, 0.8 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-contour%-label"[^>]*fill="#ff0000"')
  assert_match(svg, 'class="polar%-contour%-label"[^>]*fill="#00ff00"')
  assert_match(svg, 'class="polar%-contour%-label"[^>]*fill%-opacity="0.3"')
  assert_match(svg, 'class="polar%-contour%-label"[^>]*fill%-opacity="0.7"')
  assert_match(svg, 'class="polar%-contour%-label"[^>]*stroke="#fef3c7" stroke%-width="2"')
  assert_match(svg, 'class="polar%-contour%-label"[^>]*stroke="#e0f2fe" stroke%-width="4"')
  assert_match(svg, 'class="polar%-contour%-label"[^>]*stroke%-opacity="0.4"')
  assert_match(svg, 'class="polar%-contour%-label"[^>]*stroke%-opacity="0.8"')
  local contour = fig:to_scene().polar.contours[1]
  assert_equal(contour.label_colors[1], "#ff0000")
  assert_equal(contour.labelalphas[2], 0.7)
  assert_equal(contour.label_halo_colors[2], "#e0f2fe")
  assert_equal(contour.label_halo_widths[1], 2)
  assert_equal(contour.label_halo_alphas[2], 0.8)
  assert_error("one entry per level", function()
    contour_fig({ label_colors = { "#ff0000" } })
  end)
  assert_error("one entry per level", function()
    contour_fig({ label_halo_widths = { 2 } })
  end)
  assert_error("must be <= 1", function()
    contour_fig({ labelalphas = { 0.5, 2 } })
  end)
  assert_error("must be <= 1", function()
    contour_fig({ label_halo_alphas = { 0.5, 2 } })
  end)
end)
