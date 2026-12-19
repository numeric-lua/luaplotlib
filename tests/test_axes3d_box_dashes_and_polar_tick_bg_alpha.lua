local plt = require("luaplotlib")

test("figure3d boxes accept dashed outlines and box line caps", function()
  local fig = plt.figure3d()
  fig:plot({ 0, 1 }, { 0, 1 }, { 0, 1 })
  fig:title("3-D title", {
    backgroundcolor = "#ffffff", backgroundedgecolor = "#000000",
    backgroundedgewidth = 1, backgroundlinestyle = "dashed",
  })
  fig:axes_label_style({
    backgroundcolor = "#f8fafc", backgroundedgecolor = "#000000",
    backgroundedgewidth = 1, backgroundlinestyle = "dotted",
  })
  fig:tick_style({
    backgroundcolor = "#ffffff", backgroundedgecolor = "#000000",
    backgroundedgewidth = 1, backgroundlinestyle = "dashed",
  })
  fig:box_style({ capstyle = "round" })
  local svg = fig:to_svg()
  assert_match(svg, 'class="title%-background"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="axis%-label%-background"[^>]*stroke%-dasharray="2 3"')
  assert_match(svg, 'class="tick%-label%-background"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="axes3d%-box%-line"[^>]*stroke%-linecap="round"')
  local scene = fig:to_scene()
  assert_equal(scene.title_backgroundlinestyle, "dashed")
  assert_equal(scene.label_backgroundlinestyle, "dotted")
  assert_equal(scene.tick_backgroundlinestyle, "dashed")
  assert_equal(scene.box_capstyle, "round")
  assert_error("must be solid, dashed, or dotted", function()
    plt.figure3d():title("t", { backgroundlinestyle = "bad" })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    plt.figure3d():axes_label_style({ backgroundlinestyle = "bad" })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    plt.figure3d():tick_style({ backgroundlinestyle = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure3d():box_style({ capstyle = "bad" })
  end)
end)

test("polar tick background outlines accept per-axis alpha overrides", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar({ 0, 1 }, { 2, 3 })
  fig:polar_axes_style({
    tick_backgroundcolor = "#ffffff",
    tick_backgroundedgecolor = "#000000",
    tick_backgroundedgewidth = 1,
    tick_backgroundedgealpha = 0.5,
    theta_tick_backgroundedgealpha = 0.3,
    r_tick_backgroundedgealpha = 0.7,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="theta%-tick%-background"[^>]*stroke%-opacity="0.3"')
  assert_match(svg, 'class="r%-tick%-background"[^>]*stroke%-opacity="0.7"')
  local style = fig:to_scene().polar_axes_style
  assert_equal(style.theta_tick_backgroundedgealpha, 0.3)
  assert_equal(style.r_tick_backgroundedgealpha, 0.7)
  assert_error("must be <= 1", function()
    local f = plt.figure(); f:polar_axes_style({
      theta_tick_backgroundedgealpha = 2 })
  end)
  assert_error("must be <= 1", function()
    local f = plt.figure(); f:polar_axes_style({
      r_tick_backgroundedgealpha = 2 })
  end)
end)
