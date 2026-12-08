local plt = require("luaplotlib")

local function contour_fig(opts)
  local fig = plt.figure()
  local options = {
    levels = { 0.5, 1.0, 1.5 }, labels = true,
    label_backgroundcolor = "#ffffff",
  }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:contour({ { 0, 1, 2 }, { 1, 2, 1 }, { 2, 1, 0 } }, options)
  return fig
end

test("contour label backgrounds accept per-level styles", function()
  local fig = contour_fig({
    label_backgroundcolors = { "#fef3c7", "#e0f2fe", "#ede9fe" },
    label_backgroundalphas = { 0.3, 0.6, 0.9 },
    label_backgroundpads = { 2, 4, 6 },
    label_backgroundedgecolors = { "#b45309", "#1d4ed8", "#6d28d9" },
    label_backgroundedgewidths = { 1, 2, 3 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="contour%-label%-background"[^>]*fill="#fef3c7" fill%-opacity="0.3"')
  assert_match(svg, 'class="contour%-label%-background"[^>]*fill="#ede9fe" fill%-opacity="0.9"')
  assert_match(svg, 'class="contour%-label%-background"[^>]*stroke="#b45309" stroke%-width="1"')
  assert_match(svg, 'class="contour%-label%-background"[^>]*stroke="#6d28d9" stroke%-width="3"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].label_backgroundcolor, "#fef3c7")
  assert_equal(scene.series[2].label_backgroundalpha, 0.6)
  assert_equal(scene.series[2].label_backgroundpad, 4)
  assert_equal(scene.series[3].label_backgroundedgecolor, "#6d28d9")
  assert_equal(scene.series[3].label_backgroundedgewidth, 3)
  assert_error("one entry per level", function()
    contour_fig({ label_backgroundcolors = { "#ffffff" } })
  end)
  assert_error("one entry per level", function()
    contour_fig({ label_backgroundpads = { 2 } })
  end)
  assert_error("must be <= 1", function()
    contour_fig({ label_backgroundalphas = { 0.5, 2, 0.5 } })
  end)
  assert_error("must be >= 0", function()
    contour_fig({ label_backgroundedgewidths = { 1, -1, 1 } })
  end)
  assert_error("label_backgroundedgecolor must be a", function()
    contour_fig({ label_backgroundedgecolor = "123" })
  end)
end)
