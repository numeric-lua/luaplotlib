local plt = require("luaplotlib")

test("polar contour label boxes accept per-level arrays", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_contour({
    { 0, 1, 2, 3 }, { 1, 2, 3, 4 }, { 2, 3, 4, 5 }, { 3, 4, 5, 6 },
  }, {
    levels = { 0.5, 2.5 }, labels = true,
    label_backgroundcolors = { "#ffffff", "#fef3c7" },
    label_backgroundalphas = { 0.6, 0.85 },
    label_backgroundpads = { 2, 5 },
    label_backgroundedgecolors = { "#1d4ed8", "#b45309" },
    label_backgroundedgewidths = { 1, 2.5 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-contour%-label%-background"[^>]*fill="#ffffff" fill%-opacity="0.6" stroke="#1d4ed8" stroke%-width="1"')
  assert_match(svg, 'class="polar%-contour%-label%-background"[^>]*fill="#fef3c7" fill%-opacity="0.85" stroke="#b45309" stroke%-width="2.5"')
  local contour = fig:to_scene().polar.contours[1]
  assert_equal(contour.label_backgroundcolors[2], "#fef3c7")
  assert_equal(contour.label_backgroundalphas[2], 0.85)
  assert_equal(contour.label_backgroundpads[2], 5)
  assert_equal(contour.label_backgroundedgecolors[1], "#1d4ed8")
  assert_equal(contour.label_backgroundedgewidths[2], 2.5)
  assert_error("must have one entry per level", function()
    plt.figure():polar_contour({ { 0, 1 }, { 1, 0 } },
      { levels = { 0.5, 1.5 }, label_backgroundcolors = { "#ffffff" } })
  end)
  assert_error("must be <= 1", function()
    plt.figure():polar_contour({ { 0, 1 }, { 1, 0 } },
      { levels = { 0.5, 1.5 }, label_backgroundalphas = { 0.5, 2 } })
  end)
  assert_error("must be >= 0", function()
    plt.figure():polar_contour({ { 0, 1 }, { 1, 0 } },
      { levels = { 0.5, 1.5 }, label_backgroundpads = { 2, -1 } })
  end)
  assert_error("must be >= 0", function()
    plt.figure():polar_contour({ { 0, 1 }, { 1, 0 } },
      { levels = { 0.5, 1.5 }, label_backgroundedgewidths = { 1, -1 } })
  end)
end)
