local plt = require("luaplotlib")

test("title and axis label boxes accept outline line joins", function()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 2, 3 })
  fig:title("Title", {
    backgroundcolor = "#ffffff", backgroundedgecolor = "#000000",
    backgroundedgewidth = 1, backgroundlinejoin = "round",
  })
  fig:axis_label_style({
    backgroundcolor = "#f8fafc", backgroundedgecolor = "#94a3b8",
    backgroundedgewidth = 1, backgroundlinejoin = "bevel",
  })
  fig:xlabel("x")
  fig:ylabel("y", { backgroundlinejoin = "round" })
  local svg = fig:to_svg()
  assert_match(svg, 'class="title%-background"[^>]*stroke%-linejoin="round"')
  assert_match(svg, 'class="xlabel%-background"[^>]*stroke%-linejoin="bevel"')
  assert_match(svg, 'class="ylabel%-background"[^>]*stroke%-linejoin="round"')
  local scene = fig:to_scene()
  assert_equal(scene.title_backgroundlinejoin, "round")
  assert_equal(scene.xlabel_backgroundlinejoin, "bevel")
  assert_equal(scene.ylabel_backgroundlinejoin, "round")
  assert_error("must be miter, round, or bevel", function()
    local f = plt.figure(); f:title("t", { backgroundlinejoin = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    local f = plt.figure(); f:xlabel("x", { backgroundlinejoin = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    local f = plt.figure(); f:ylabel("y", { backgroundlinejoin = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    local f = plt.figure(); f:axis_label_style({ backgroundlinejoin = "bad" })
  end)
end)

test("tick label and polar tick boxes accept outline line joins", function()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 2, 3 })
  fig:tick_label_style({
    backgroundcolor = "#ffffff", backgroundedgecolor = "#000000",
    backgroundedgewidth = 1, backgroundlinejoin = "round",
  })
  assert_match(fig:to_svg(), 'class="tick%-label%-background"[^>]*stroke%-linejoin="round"')
  assert_equal(fig:to_scene().ticklabel_backgroundlinejoin, "round")
  assert_error("must be miter, round, or bevel", function()
    local f = plt.figure(); f:tick_label_style({ backgroundlinejoin = "bad" })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar({ 0, 1 }, { 2, 3 })
  polar:polar_axes_style({
    tick_backgroundcolor = "#ffffff", tick_backgroundedgecolor = "#000000",
    tick_backgroundedgewidth = 1, tick_backgroundlinejoin = "bevel",
  })
  polar:title("Polar title", {
    backgroundcolor = "#ffffff", backgroundedgecolor = "#000000",
    backgroundedgewidth = 1, backgroundlinejoin = "round",
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="theta%-tick%-background"[^>]*stroke%-linejoin="bevel"')
  assert_match(psvg, 'class="r%-tick%-background"[^>]*stroke%-linejoin="bevel"')
  assert_match(psvg, 'class="title%-background"[^>]*stroke%-linejoin="round"')
  local pscene = polar:to_scene()
  assert_equal(pscene.polar_axes_style.tick_backgroundlinejoin, "bevel")
  assert_equal(pscene.title_backgroundlinejoin, "round")
  assert_error("must be miter, round, or bevel", function()
    local f = plt.figure(); f:polar_axes_style({ tick_backgroundlinejoin = "bad" })
  end)
end)
