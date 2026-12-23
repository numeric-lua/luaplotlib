local plt = require("luaplotlib")

test("contour label boxes accept outline styles, alphas, and joins", function()
  local fig = plt.figure()
  fig:contour({
    { 0, 1, 2, 3 }, { 1, 2, 3, 4 }, { 2, 3, 4, 5 }, { 3, 4, 5, 6 },
  }, {
    levels = { 0.5, 2.5, 4.5 }, labels = true,
    label_backgroundcolor = "#ffffff",
    label_backgroundedgecolor = "#000000", label_backgroundedgewidth = 2,
    label_backgroundedgealpha = 0.5,
    label_backgroundedgealphas = { 0.2, 0.5, 0.8 },
    label_backgroundlinestyle = "dotted",
    label_backgroundlinestyles = { "dashed", "dotted", "solid" },
    label_backgroundlinejoin = "bevel",
    label_backgroundlinejoins = { "round", "bevel", "round" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="contour%-label%-background"[^>]*stroke%-opacity="0.2" stroke%-dasharray="6 4" stroke%-linejoin="round"')
  assert_match(svg, 'class="contour%-label%-background"[^>]*stroke%-opacity="0.5" stroke%-dasharray="2 3" stroke%-linejoin="bevel"')
  assert_match(svg, 'class="contour%-label%-background"[^>]*stroke%-opacity="0.8" stroke%-linejoin="round"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].label_backgroundedgealpha, 0.2)
  assert_equal(scene.series[2].label_backgroundlinestyle, "dotted")
  assert_equal(scene.series[3].label_backgroundlinejoin, "round")
  assert_error("must be solid, dashed, or dotted", function()
    plt.figure():contour({ { 0, 1, 2 }, { 1, 2, 3 }, { 2, 3, 4 } },
      { labels = true, label_backgroundlinestyle = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure():contour({ { 0, 1, 2 }, { 1, 2, 3 }, { 2, 3, 4 } },
      { labels = true, label_backgroundlinejoin = "bad" })
  end)
  assert_error("must be <= 1", function()
    plt.figure():contour({ { 0, 1, 2 }, { 1, 2, 3 }, { 2, 3, 4 } },
      { labels = true, label_backgroundedgealpha = 2 })
  end)
  assert_error("must have one entry per level", function()
    plt.figure():contour({ { 0, 1, 2 }, { 1, 2, 3 }, { 2, 3, 4 } },
      { levels = 2, labels = true, label_backgroundlinestyles = { "solid" } })
  end)
end)
