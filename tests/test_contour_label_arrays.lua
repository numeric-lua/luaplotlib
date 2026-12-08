local plt = require("luaplotlib")

local function contour_fig(opts)
  local fig = plt.figure()
  local options = { levels = { 0.5, 1.0, 1.5 }, labels = true }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:contour({ { 0, 1, 2 }, { 1, 2, 1 }, { 2, 1, 0 } }, options)
  return fig
end

test("contour labels accept per-level colors and opacity", function()
  local fig = contour_fig({
    label_colors = { "#ff0000", "#00ff00", "#0000ff" },
    labelalphas = { 0.3, 0.6, 0.9 },
    label_halo_colors = { "#fef3c7", "#e0f2fe", "#ede9fe" },
    label_halo_widths = { 2, 3, 4 },
    label_halo_alphas = { 0.4, 0.6, 0.8 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="contour%-label"[^>]*fill="#ff0000"')
  assert_match(svg, 'class="contour%-label"[^>]*fill="#0000ff"')
  assert_match(svg, 'class="contour%-label"[^>]*fill%-opacity="0.3"')
  assert_match(svg, 'class="contour%-label"[^>]*fill%-opacity="0.9"')
  assert_match(svg, 'class="contour%-label"[^>]*stroke="#fef3c7" stroke%-width="2"')
  assert_match(svg, 'class="contour%-label"[^>]*stroke="#ede9fe" stroke%-width="4"')
  assert_match(svg, 'class="contour%-label"[^>]*stroke%-opacity="0.4"')
  assert_match(svg, 'class="contour%-label"[^>]*stroke%-opacity="0.8"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].label_color, "#ff0000")
  assert_equal(scene.series[1].labelalpha, 0.3)
  assert_equal(scene.series[3].label_halo_color, "#ede9fe")
  assert_equal(scene.series[2].label_halo_width, 3)
  assert_equal(scene.series[3].label_halo_alpha, 0.8)
  assert_error("one entry per level", function()
    contour_fig({ label_colors = { "#ff0000" } })
  end)
  assert_error("one entry per level", function()
    contour_fig({ label_halo_widths = { 2 } })
  end)
  assert_error("must be <= 1", function()
    contour_fig({ labelalphas = { 0.5, 2, 0.5 } })
  end)
  assert_error("must be <= 1", function()
    contour_fig({ label_halo_alphas = { 0.5, 2, 0.5 } })
  end)
  assert_error("must be <= 1", function()
    contour_fig({ label_halo_alpha = 2 })
  end)
end)
