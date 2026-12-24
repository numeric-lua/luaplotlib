local plt = require("luaplotlib")

test("contour label boxes accept outline caps", function()
  local fig = plt.figure()
  fig:contour({
    { 0, 1, 2, 3 }, { 1, 2, 3, 4 }, { 2, 3, 4, 5 }, { 3, 4, 5, 6 },
  }, {
    levels = { 0.5, 2.5, 4.5 }, labels = true,
    label_backgroundcolor = "#ffffff",
    label_backgroundedgecolor = "#000000", label_backgroundedgewidth = 2,
    label_backgroundlinecap = "butt",
    label_backgroundlinecaps = { "round", "square", "round" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="contour%-label%-background"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="contour%-label%-background"[^>]*stroke%-linecap="square"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].label_backgroundlinecap, "round")
  assert_error("must be round, butt, or square", function()
    plt.figure():contour({ { 0, 1 }, { 1, 0 } },
      { label_backgroundlinecap = "bad" })
  end)
  assert_error("must have one entry per level", function()
    plt.figure():contour({ { 0, 1 }, { 1, 0 } },
      { levels = { 0.5, 1.5 }, label_backgroundlinecaps = { "round" } })
  end)
end)

test("polar contour label boxes accept outline caps", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_contour({
    { 0, 1, 2, 3 }, { 1, 2, 3, 4 }, { 2, 3, 4, 5 }, { 3, 4, 5, 6 },
  }, {
    levels = { 0.5, 2.5 }, labels = true,
    label_backgroundcolor = "#ffffff",
    label_backgroundedgecolor = "#000000", label_backgroundedgewidth = 2,
    label_backgroundlinecap = "butt",
    label_backgroundlinecaps = { "square", "round" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-contour%-label%-background"[^>]*stroke%-linecap="square"')
  assert_match(svg, 'class="polar%-contour%-label%-background"[^>]*stroke%-linecap="round"')
  local contour = fig:to_scene().polar.contours[1]
  assert_equal(contour.label_backgroundlinecap, "butt")
  assert_equal(contour.label_backgroundlinecaps[1], "square")
  assert_error("must be round, butt, or square", function()
    plt.figure():polar_contour({ { 0, 1 }, { 1, 0 } },
      { label_backgroundlinecap = "bad" })
  end)
end)

test("3D box lines accept line joins", function()
  local fig = plt.figure3d({ width = 480, height = 360 })
  fig:box_style({ linejoin = "round" })
  fig:plot({ 1, 2 }, { 1, 2 }, { 1, 2 })
  local svg = fig:to_svg()
  assert_match(svg, 'class="axes3d%-box%-line"[^>]*stroke%-linejoin="round"')
  assert_equal(fig:to_scene().box_linejoin, "round")
  assert_error("must be miter, round, or bevel", function()
    plt.figure3d():box_style({ linejoin = "bad" })
  end)
end)
