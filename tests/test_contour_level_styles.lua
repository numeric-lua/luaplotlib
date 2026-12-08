local plt = require("luaplotlib")

local function contour_fig(opts)
  local fig = plt.figure()
  local options = { levels = { 0.5, 1.0, 1.5 }, labels = true }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:contour({ { 0, 1, 2 }, { 1, 2, 1 }, { 2, 1, 0 } }, options)
  return fig
end

test("contour levels accept per-level colors and opacity", function()
  local fig = contour_fig({
    colors = { "#ff0000", "#00ff00", "#0000ff" },
    alphas = { 0.3, 0.6, 0.9 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="contour%-segment"[^>]*stroke="#ff0000"[^>]*stroke%-opacity="0.3"')
  assert_match(svg, 'class="contour%-segment"[^>]*stroke="#0000ff"[^>]*stroke%-opacity="0.9"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.color, "#ff0000")
  assert_equal(scene.series[1].style.alpha, 0.3)
  assert_equal(scene.series[2].style.color, "#00ff00")
  assert_equal(scene.series[2].style.alpha, 0.6)
  assert_equal(scene.series[3].style.color, "#0000ff")
  assert_equal(scene.series[3].style.alpha, 0.9)
  assert_error("one entry per level", function()
    contour_fig({ colors = { "#ff0000" } })
  end)
  assert_error("one entry per level", function()
    contour_fig({ alphas = { 0.5 } })
  end)
  assert_error("must be <= 1", function()
    contour_fig({ alphas = { 0.5, 2, 0.5 } })
  end)
end)

test("contour labels accept opacity and halo styling", function()
  local fig = contour_fig({
    labelalpha = 0.6, label_halo_color = "#fef3c7", label_halo_width = 2,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="contour%-label"[^>]*fill%-opacity="0.6"')
  assert_match(svg, 'class="contour%-label"[^>]*paint%-order="stroke" stroke="#fef3c7" stroke%-width="2"')
  local series = fig:to_scene().series[1]
  assert_equal(series.labelalpha, 0.6)
  assert_equal(series.label_halo_color, "#fef3c7")
  assert_equal(series.label_halo_width, 2)
  assert_error("labelalpha must be <= 1", function()
    contour_fig({ labelalpha = 2 })
  end)
  assert_error("label_halo_color must be a", function()
    contour_fig({ label_halo_color = "123" })
  end)
  assert_error("label_halo_width must be >= 0", function()
    contour_fig({ label_halo_width = -1 })
  end)
end)
