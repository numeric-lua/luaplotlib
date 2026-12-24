local plt = require("luaplotlib")

test("broken_barh accepts per-range line caps", function()
  local fig = plt.figure()
  fig:broken_barh({ { 1, 2 }, { 4, 1 } }, { 2, 1 }, {
    edgecolor = "#000000",
    linecap = "butt",
    linecaps = { "round", "square" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="broken%-barh"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="broken%-barh"[^>]*stroke%-linecap="square"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.linecap, "butt")
  assert_equal(style.linecaps[2], "square")
  assert_error("must be round, butt, or square", function()
    plt.figure():broken_barh({{1,2}}, {1,1}, { linecaps = { "bad" } })
  end)
  assert_error("must have one entry per range", function()
    plt.figure():broken_barh({{1,2},{4,1}}, {1,1}, { linecaps = { "round" } })
  end)
end)

test("legend and colorbar frames accept line caps", function()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 2, 3 }, { label = "s" })
  fig:legend({ framelinecap = "round" })
  local svg = fig:to_svg()
  assert_match(svg, 'class="legend%-frame"[^>]*stroke%-linecap="round"')
  assert_equal(fig:to_scene().legend_style.framelinecap, "round")
  assert_error("must be round, butt, or square", function()
    plt.figure():legend({ framelinecap = "bad" })
  end)

  local cb = plt.figure()
  cb:imshow({ { 1, 2 }, { 3, 4 } }, {
    colorbar = true, colorbar_label = "value",
  })
  cb:colorbar_style({ framelinecap = "square" })
  assert_match(cb:to_svg(), 'class="colorbar%-frame"[^>]*stroke%-linecap="square"')
  assert_equal(cb:to_scene().colorbar_style.framelinecap, "square")
  assert_error("must be round, butt, or square", function()
    plt.figure():colorbar_style({ framelinecap = "bad" })
  end)
end)

test("polar frame and grid accept independent line caps", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar({ 0, 1 }, { 2, 3 })
  fig:polar_axes_style({
    frame_capstyle = "round",
    grid_capstyle = "butt",
    theta_grid_capstyle = "square",
    r_grid_capstyle = "round",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-frame"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="polar%-spoke"[^>]*stroke%-linecap="square"')
  assert_match(svg, 'class="polar%-circle"[^>]*stroke%-linecap="round"')
  local style = fig:to_scene().polar_axes_style
  assert_equal(style.frame_capstyle, "round")
  assert_equal(style.theta_grid_capstyle, "square")
  assert_equal(style.r_grid_capstyle, "round")
  assert_error("must be round, butt, or square", function()
    plt.figure():polar_axes_style({ frame_capstyle = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():polar_axes_style({ theta_grid_capstyle = "bad" })
  end)
end)
