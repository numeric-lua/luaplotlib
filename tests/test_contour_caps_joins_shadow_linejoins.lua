local plt = require("luaplotlib")

test("Cartesian contour accepts line joins and caps", function()
  local fig = plt.figure()
  fig:contour({ { 0, 1, 2 }, { 1, 2, 1 }, { 2, 1, 0 } }, {
    levels = { 0.5 }, linecap = "round", linejoin = "bevel",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="contour%-segment"[^>]*stroke%-linecap="round" stroke%-linejoin="bevel"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.linecap, "round")
  assert_equal(style.linejoin, "bevel")
  assert_error("must be round, butt, or square", function()
    plt.figure():contour({ { 0, 1 }, { 1, 0 } }, { linecap = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure():contour({ { 0, 1 }, { 1, 0 } }, { linejoin = "bad" })
  end)
end)

test("polar contour accepts line joins and caps", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_contour({ { 0, 1, 2 }, { 1, 2, 1 }, { 2, 1, 0 } }, {
    levels = { 0.5 }, linecap = "butt", linejoin = "bevel",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-contour%-line"[^>]*stroke%-linecap="butt" stroke%-linejoin="bevel"')
  local style = fig:to_scene().polar.contours[1].style
  assert_equal(style.linecap, "butt")
  assert_equal(style.linejoin, "bevel")
  assert_error("must be round, butt, or square", function()
    local f = plt.figure(); f:polar_contour({ { 0, 1 }, { 1, 0 } },
      { linecap = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    local f = plt.figure(); f:polar_contour({ { 0, 1 }, { 1, 0 } },
      { linejoin = "bad" })
  end)
end)

test("pie shadow outlines accept per-slice line joins", function()
  local fig = plt.figure()
  fig:pie({ 2, 3, 5 }, {
    shadow = true,
    shadow_edgecolor = "#000000", shadow_edgewidth = 1,
    shadow_linejoin = "miter",
    shadow_linejoins = { "round", "bevel", "round" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="pie%-shadow"[^>]*stroke%-linejoin="round"')
  assert_match(svg, 'class="pie%-shadow"[^>]*stroke%-linejoin="bevel"')
  local pie = fig:to_scene().pie
  assert_equal(pie.shadow_linejoin, "miter")
  assert_equal(pie.shadow_linejoins[2], "bevel")
  assert_error("must have one entry per slice", function()
    plt.figure():pie({1,2},{ shadow_linejoins = { "round" } })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure():pie({1,2},{ shadow_linejoins = { "round", "bad" } })
  end)
end)
