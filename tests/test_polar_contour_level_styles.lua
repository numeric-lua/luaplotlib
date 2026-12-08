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

test("polar contour levels accept per-level colors and opacity", function()
  local fig = contour_fig({
    colors = { "#ff0000", "#00ff00" },
    alphas = { 0.3, 0.7 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-contour%-line"[^>]*stroke="#ff0000"[^>]*stroke%-opacity="0.3"')
  assert_match(svg, 'class="polar%-contour%-line"[^>]*stroke="#00ff00"[^>]*stroke%-opacity="0.7"')
  local scene = fig:to_scene().polar.contours[1]
  assert_equal(scene.levels[1].color, "#ff0000")
  assert_equal(scene.levels[1].alpha, 0.3)
  assert_equal(scene.levels[2].color, "#00ff00")
  assert_equal(scene.levels[2].alpha, 0.7)
  assert_error("one entry per level", function()
    contour_fig({ colors = { "#ff0000" } })
  end)
  assert_error("one entry per level", function()
    contour_fig({ alphas = { 0.5 } })
  end)
  assert_error("must be <= 1", function()
    contour_fig({ alphas = { 0.5, 2 } })
  end)
end)

test("polar contour labels accept opacity and halo controls", function()
  local fig = contour_fig({
    labelalpha = 0.6, label_halo_color = "#fef3c7",
    label_halo_width = 4, label_halo_alpha = 0.5,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-contour%-label"[^>]*fill%-opacity="0.6"')
  assert_match(svg, 'class="polar%-contour%-label"[^>]*stroke="#fef3c7" stroke%-width="4"')
  assert_match(svg, 'class="polar%-contour%-label"[^>]*stroke%-opacity="0.5"')
  local contour = fig:to_scene().polar.contours[1]
  assert_equal(contour.labelalpha, 0.6)
  assert_equal(contour.label_halo_width, 4)
  assert_equal(contour.label_halo_alpha, 0.5)
  assert_error("labelalpha must be <= 1", function()
    contour_fig({ labelalpha = 2 })
  end)
  assert_error("label_halo_width must be >= 0", function()
    contour_fig({ label_halo_width = -1 })
  end)
  assert_error("label_halo_alpha must be <= 1", function()
    contour_fig({ label_halo_alpha = 2 })
  end)
end)
