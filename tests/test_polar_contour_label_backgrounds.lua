local plt = require("luaplotlib")

test("polar contour labels accept backing boxes", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_contour({
    { 0, 1, 2, 3 }, { 1, 2, 3, 4 }, { 2, 3, 4, 5 }, { 3, 4, 5, 6 },
  }, {
    levels = { 0.5, 2.5 }, labels = true,
    label_backgroundcolor = "#ffffff",
    label_backgroundalpha = 0.7,
    label_backgroundpad = 4,
    label_backgroundedgecolor = "#000000",
    label_backgroundedgewidth = 2,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-contour%-label%-background"[^>]*fill="#ffffff" fill%-opacity="0.7" stroke="#000000" stroke%-width="2" transform="rotate%(')
  local contour = fig:to_scene().polar.contours[1]
  assert_equal(contour.label_backgroundcolor, "#ffffff")
  assert_equal(contour.label_backgroundalpha, 0.7)
  assert_equal(contour.label_backgroundpad, 4)
  assert_equal(contour.label_backgroundedgecolor, "#000000")
  assert_equal(contour.label_backgroundedgewidth, 2)
  assert_error("#RGB", function()
    plt.figure():polar_contour({ { 0, 1 }, { 1, 0 } },
      { label_backgroundcolor = "123" })
  end)
  assert_error("must be <= 1", function()
    plt.figure():polar_contour({ { 0, 1 }, { 1, 0 } },
      { label_backgroundalpha = 2 })
  end)
  assert_error("must be >= 0", function()
    plt.figure():polar_contour({ { 0, 1 }, { 1, 0 } },
      { label_backgroundpad = -1 })
  end)
end)
