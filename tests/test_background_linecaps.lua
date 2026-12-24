local plt = require("luaplotlib")

test("tick and axis label boxes accept outline caps", function()
  local fig = plt.figure()
  fig:tick_label_style({
    backgroundcolor = "#ffffff", backgroundedgecolor = "#000000",
    backgroundlinecap = "square",
  })
  fig:axis_label_style({
    backgroundcolor = "#ffffff", backgroundedgecolor = "#000000",
    backgroundlinecap = "round",
  })
  fig:xlabel("x", { backgroundlinecap = "square" })
  fig:ylabel("y")
  local svg = fig:to_svg()
  assert_match(svg, 'class="tick%-label%-background"[^>]*stroke%-linecap="square"')
  assert_match(svg, 'class="xlabel%-background"[^>]*stroke%-linecap="square"')
  assert_match(svg, 'class="ylabel%-background"[^>]*stroke%-linecap="round"')
  local scene = fig:to_scene()
  assert_equal(scene.ticklabel_backgroundlinecap, "square")
  assert_equal(scene.xlabel_backgroundlinecap, "square")
  assert_equal(scene.ylabel_backgroundlinecap, "round")
  assert_error("must be round, butt, or square", function()
    plt.figure():tick_label_style({ backgroundlinecap = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():axis_label_style({ backgroundlinecap = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():xlabel("x", { backgroundlinecap = "bad" })
  end)
end)

test("polar tick boxes accept outline caps", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar({ 0, 1 }, { 2, 3 })
  fig:polar_axes_style({
    tick_backgroundcolor = "#ffffff", tick_backgroundedgecolor = "#000000",
    tick_backgroundlinecap = "square",
    theta_tick_backgroundlinecap = "round",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="theta%-tick%-background"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="r%-tick%-background"[^>]*stroke%-linecap="square"')
  local axes = fig:to_scene().polar_axes_style
  assert_equal(axes.tick_backgroundlinecap, "square")
  assert_equal(axes.theta_tick_backgroundlinecap, "round")
  assert_error("must be round, butt, or square", function()
    plt.figure():polar_axes_style({ tick_backgroundlinecap = "bad" })
  end)
end)

test("colorbar tick and title boxes accept outline caps", function()
  local fig = plt.figure()
  fig:imshow({ { 1, 2 }, { 3, 4 } }, {
    colorbar = true, colorbar_label = "value",
  })
  fig:colorbar_style({
    tickbackgroundcolor = "#ffffff", tickbackgroundedgecolor = "#000000",
    tickbackgroundlinecap = "round",
    titlebackgroundcolor = "#ffffff", titlebackgroundedgecolor = "#000000",
    titlebackgroundlinecap = "square",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-label%-background"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="colorbar%-title%-background"[^>]*stroke%-linecap="square"')
  local cb = fig:to_scene().colorbar_style
  assert_equal(cb.tickbackgroundlinecap, "round")
  assert_equal(cb.titlebackgroundlinecap, "square")
  assert_error("must be round, butt, or square", function()
    plt.figure():colorbar_style({ tickbackgroundlinecap = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():colorbar_style({ titlebackgroundlinecap = "bad" })
  end)
end)
