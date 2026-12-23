local plt = require("luaplotlib")

test("axhspan and axvspan accept caps, line alpha, and corners", function()
  local fig = plt.figure()
  fig:axhspan(1, 2, {
    edgecolor = "#000000", edgewidth = 2, edgealpha = 0.8,
    linealpha = 0.4, linecap = "square", corner = 5,
  })
  fig:axvspan(1, 2, {
    edgecolor = "#000000", edgewidth = 2, edgealpha = 0.8,
    linealpha = 0.5, linecap = "round", corner = 3,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="span axhspan"[^>]*rx="5"[^>]*stroke%-opacity="0.4"[^>]*stroke%-linecap="square"')
  assert_match(svg, 'class="span axvspan"[^>]*rx="3"[^>]*stroke%-opacity="0.5"[^>]*stroke%-linecap="round"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.linealpha, 0.4)
  assert_equal(scene.series[1].style.linecap, "square")
  assert_equal(scene.series[1].style.corner, 5)
  assert_equal(scene.series[2].style.corner, 3)
  assert_error("must be round, butt, or square", function()
    plt.figure():axhspan(1, 2, { linecap = "bad" })
  end)
  assert_error("must be <= 1", function()
    plt.figure():axvspan(1, 2, { linealpha = 2 })
  end)
  assert_error("must be >= 0", function()
    plt.figure():axhspan(1, 2, { corner = -1 })
  end)
end)

test("polar contour label boxes accept corner radii", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_contour({
    { 0, 1, 2, 3 }, { 1, 2, 3, 4 }, { 2, 3, 4, 5 }, { 3, 4, 5, 6 },
  }, {
    levels = { 0.5, 2.5 }, labels = true,
    label_backgroundcolor = "#ffffff",
    label_backgroundcorner = 4,
    label_backgroundcorners = { 2, 6 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-contour%-label%-background"[^>]*rx="2"')
  assert_match(svg, 'class="polar%-contour%-label%-background"[^>]*rx="6"')
  local contour = fig:to_scene().polar.contours[1]
  assert_equal(contour.label_backgroundcorner, 4)
  assert_equal(contour.label_backgroundcorners[2], 6)
  assert_error("must be >= 0", function()
    plt.figure():polar_contour({ { 0, 1 }, { 1, 0 } },
      { label_backgroundcorner = -1 })
  end)
  assert_error("must have one entry per level", function()
    plt.figure():polar_contour({ { 0, 1 }, { 1, 0 } },
      { levels = { 0.5, 1.5 }, label_backgroundcorners = { 2 } })
  end)
end)
