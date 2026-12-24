local plt = require("luaplotlib")

test("contour labels accept italic and background corners", function()
  local fig = plt.figure()
  fig:contour({
    { 0, 1, 2, 3 }, { 1, 2, 3, 4 }, { 2, 3, 4, 5 }, { 3, 4, 5, 6 },
  }, {
    levels = { 0.5, 2.5, 4.5 }, labels = true,
    label_fontstyle = "italic",
    label_backgroundcolor = "#ffffff",
    label_backgroundcorner = 4,
    label_backgroundcorners = { 2, 4, 6 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="contour%-label"[^>]*font%-style="italic"')
  assert_match(svg, 'class="contour%-label%-background"[^>]*rx="2"')
  assert_match(svg, 'class="contour%-label%-background"[^>]*rx="4"')
  assert_match(svg, 'class="contour%-label%-background"[^>]*rx="6"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].label_fontstyle, "italic")
  assert_equal(scene.series[2].label_backgroundcorner, 4)
  assert_equal(scene.series[3].label_backgroundcorner, 6)
  assert_error("must be 'normal' or 'italic'", function()
    plt.figure():contour({ { 0, 1 }, { 1, 0 } }, { label_fontstyle = "oblique" })
  end)
  assert_error("must be >= 0", function()
    plt.figure():contour({ { 0, 1 }, { 1, 0 } },
      { label_backgroundcorner = -1 })
  end)
  assert_error("must have one entry per level", function()
    plt.figure():contour({ { 0, 1 }, { 1, 0 } },
      { levels = { 0.5, 1.5 }, label_backgroundcorners = { 2 } })
  end)
end)

test("polar contour labels accept italic", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_contour({
    { 0, 1, 2, 3 }, { 1, 2, 3, 4 }, { 2, 3, 4, 5 }, { 3, 4, 5, 6 },
  }, { levels = { 0.5, 2.5 }, labels = true, label_fontstyle = "italic" })
  assert_match(fig:to_svg(), 'class="polar%-contour%-label"[^>]*font%-style="italic"')
  assert_equal(fig:to_scene().polar.contours[1].label_fontstyle, "italic")
  assert_error("must be 'normal' or 'italic'", function()
    plt.figure():polar_contour({ { 0, 1 }, { 1, 0 } },
      { label_fontstyle = "oblique" })
  end)
end)

test("title background accepts line caps", function()
  local fig = plt.figure()
  fig:title("Styled", {
    backgroundcolor = "#ffffff", backgroundedgecolor = "#000000",
    backgroundedgewidth = 2, backgroundlinecap = "round",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="title%-background"[^>]*stroke%-linecap="round"')
  assert_equal(fig:to_scene().title_backgroundlinecap, "round")
  assert_error("must be round, butt, or square", function()
    plt.figure():title("Bad", { backgroundlinecap = "bad" })
  end)
end)
