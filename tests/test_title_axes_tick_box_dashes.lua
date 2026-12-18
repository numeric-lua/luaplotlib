local plt = require("luaplotlib")

test("title and axis label boxes accept dashed outlines", function()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 2, 3 })
  fig:title("Title", {
    backgroundcolor = "#ffffff", backgroundedgecolor = "#000000",
    backgroundedgewidth = 1, backgroundlinestyle = "dashed",
  })
  fig:axis_label_style({
    backgroundcolor = "#f8fafc", backgroundedgecolor = "#94a3b8",
    backgroundedgewidth = 1, backgroundlinestyle = "dashed",
  })
  fig:xlabel("x")
  fig:ylabel("y", { backgroundlinestyle = "dotted" })
  local svg = fig:to_svg()
  assert_match(svg, 'class="title%-background"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="xlabel%-background"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="ylabel%-background"[^>]*stroke%-dasharray="2 3"')
  local scene = fig:to_scene()
  assert_equal(scene.title_backgroundlinestyle, "dashed")
  assert_equal(scene.xlabel_backgroundlinestyle, "dashed")
  assert_equal(scene.ylabel_backgroundlinestyle, "dotted")
  assert_error("must be solid, dashed, or dotted", function()
    local f = plt.figure(); f:title("t", { backgroundlinestyle = "bad" })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    local f = plt.figure(); f:xlabel("x", { backgroundlinestyle = "bad" })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    local f = plt.figure(); f:ylabel("y", { backgroundlinestyle = "bad" })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    local f = plt.figure(); f:axis_label_style({ backgroundlinestyle = "bad" })
  end)
end)

test("tick labels and polar tick boxes accept dashed outlines", function()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 2, 3 })
  fig:tick_label_style({
    backgroundcolor = "#ffffff", backgroundedgecolor = "#000000",
    backgroundedgewidth = 1, backgroundlinestyle = "dotted",
  })
  fig:xticks({ 1, 2 }, { "A", "B" })
  local svg = fig:to_svg()
  assert_match(svg, 'class="tick%-label%-background"[^>]*stroke%-dasharray="2 3"')
  assert_equal(fig:to_scene().ticklabel_backgroundlinestyle, "dotted")
  assert_error("must be solid, dashed, or dotted", function()
    local f = plt.figure(); f:tick_label_style({ backgroundlinestyle = "bad" })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar({ 0, 1 }, { 2, 3 })
  polar:polar_axes_style({
    tick_backgroundcolor = "#ffffff", tick_backgroundedgecolor = "#000000",
    tick_backgroundedgewidth = 1, tick_backgroundlinestyle = "dashed",
  })
  polar:title("Polar title", {
    backgroundcolor = "#ffffff", backgroundedgecolor = "#000000",
    backgroundedgewidth = 1, backgroundlinestyle = "dotted",
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="theta%-tick%-background"[^>]*stroke%-dasharray="6 4"')
  assert_match(psvg, 'class="r%-tick%-background"[^>]*stroke%-dasharray="6 4"')
  assert_match(psvg, 'class="title%-background"[^>]*stroke%-dasharray="2 3"')
  local pscene = polar:to_scene()
  assert_equal(pscene.polar_axes_style.tick_backgroundlinestyle, "dashed")
  assert_equal(pscene.title_backgroundlinestyle, "dotted")
  assert_error("must be solid, dashed, or dotted", function()
    local f = plt.figure(); f:polar({0,1},{2,3})
    f:polar_axes_style({ tick_backgroundlinestyle = "bad" })
  end)
end)
