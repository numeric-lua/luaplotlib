local plt = require("luaplotlib")

test("hist2d and hexbin accept edgealpha for cell outlines", function()
  local hist = plt.figure()
  hist:hist2d({ 1, 2, 3, 4 }, { 1, 2, 2, 3 }, {
    bins = 2, alpha = 0.8, edgealpha = 0.4,
  })
  local svg = hist:to_svg()
  assert_match(svg, 'class="hist2d%-cell"[^>]*fill%-opacity="0.8" stroke%-opacity="0.4"')
  assert_equal(hist:to_scene().series[1].style.edgealpha, 0.4)

  local hex = plt.figure()
  hex:hexbin({ 1, 2, 3 }, { 1, 2, 3 }, {
    gridsize = 4, alpha = 0.75, edgealpha = 0.35,
  })
  assert_match(hex:to_svg(), 'class="hexbin%-cell"[^>]*fill%-opacity="0.75" stroke%-opacity="0.35"')
  assert_equal(hex:to_scene().series[1].style.edgealpha, 0.35)
  assert_error("must be <= 1", function()
    plt.figure():hist2d({1,2},{1,2},{ edgealpha = 2 })
  end)
  assert_error("must be <= 1", function()
    plt.figure():hexbin({1,2},{1,2},{ edgealpha = 2 })
  end)
end)

test("figure3d text boxes accept outline line joins", function()
  local fig = plt.figure3d()
  fig:plot({ 0, 1 }, { 0, 1 }, { 0, 1 })
  fig:title("3-D", {
    backgroundcolor = "#ffffff", backgroundedgecolor = "#000000",
    backgroundedgewidth = 1, backgroundlinejoin = "round",
  })
  fig:axes_label_style({
    backgroundcolor = "#f8fafc", backgroundedgecolor = "#000000",
    backgroundedgewidth = 1, backgroundlinejoin = "bevel",
  })
  fig:tick_style({
    backgroundcolor = "#ffffff", backgroundedgecolor = "#000000",
    backgroundedgewidth = 1, backgroundlinejoin = "round",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="title%-background"[^>]*stroke%-linejoin="round"')
  assert_match(svg, 'class="axis%-label%-background"[^>]*stroke%-linejoin="bevel"')
  assert_match(svg, 'class="tick%-label%-background"[^>]*stroke%-linejoin="round"')
  local scene = fig:to_scene()
  assert_equal(scene.title_backgroundlinejoin, "round")
  assert_equal(scene.label_backgroundlinejoin, "bevel")
  assert_equal(scene.tick_backgroundlinejoin, "round")
  assert_error("must be miter, round, or bevel", function()
    plt.figure3d():title("t", { backgroundlinejoin = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure3d():axes_label_style({ backgroundlinejoin = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure3d():tick_style({ backgroundlinejoin = "bad" })
  end)
end)

test("colorbar frames accept line joins", function()
  local fig = plt.figure()
  fig:imshow({ { 1, 2 }, { 3, 4 } }, {
    colorbar = true, colorbar_tick_values = { 1, 2.5, 4 },
  })
  fig:colorbar_style({ framelinejoin = "round" })
  assert_match(fig:to_svg(), 'class="colorbar%-frame"[^>]*stroke%-linejoin="round"')
  assert_equal(fig:to_scene().colorbar_style.framelinejoin, "round")
  assert_error("must be miter, round, or bevel", function()
    plt.figure():colorbar_style({ framelinejoin = "bad" })
  end)
end)
