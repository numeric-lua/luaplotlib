local plt = require("luaplotlib")

test("legend and colorbar title boxes accept outline opacity", function()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 2, 3 }, { label = "line" })
  fig:legend({
    title = "series",
    title_backgroundcolor = "#ffffff",
    title_backgroundedgecolor = "#0f172a",
    title_backgroundedgewidth = 2,
    title_backgroundedgealpha = 0.6,
  })
  assert_match(fig:to_svg(), 'class="legend%-title%-background"[^>]*stroke="#0f172a" stroke%-width="2" stroke%-opacity="0.6"')
  assert_equal(fig:to_scene().legend_style.title_backgroundedgealpha, 0.6)

  local heat = plt.figure()
  heat:scatter({ 1, 2, 3 }, { 2, 3, 4 }, {
    c = { 1, 2, 3 }, colorbar = true, colorbar_label = "signal",
  })
  heat:colorbar_style({
    titlebackgroundcolor = "#ffffff",
    titlebackgroundedgecolor = "#0f172a",
    titlebackgroundedgewidth = 2,
    titlebackgroundedgealpha = 0.7,
  })
  assert_match(heat:to_svg(), 'class="colorbar%-title%-background"[^>]*stroke="#0f172a" stroke%-width="2" stroke%-opacity="0.7"')
  assert_equal(heat:to_scene().colorbar_style.titlebackgroundedgealpha, 0.7)

  assert_error("must be <= 1", function()
    local f = plt.figure(); f:plot({1,2},{2,3},{label="l"})
    f:legend({ title = "s", title_backgroundedgealpha = 2 })
  end)
  assert_error("must be <= 1", function()
    local f = plt.figure(); f:scatter({1},{1},{c={1},colorbar=true})
    f:colorbar_style({ titlebackgroundedgealpha = 2 })
  end)
end)

test("3-D title, label, and tick boxes accept outline opacity", function()
  local fig = plt.figure3d()
  fig:plot({ 0, 1 }, { 0, 1 }, { 0, 1 })
  fig:title("3-D overview", {
    backgroundcolor = "#ffffff", backgroundedgecolor = "#0f172a",
    backgroundedgealpha = 0.6,
  })
  fig:axes_label_style({
    backgroundcolor = "#ffffff", backgroundedgecolor = "#0f172a",
    backgroundedgealpha = 0.7,
  })
  fig:tick_style({
    backgroundcolor = "#ffffff", backgroundedgecolor = "#0f172a",
    backgroundedgealpha = 0.8,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="title%-background"[^>]*stroke="#0f172a" stroke%-width="1" stroke%-opacity="0.6"')
  assert_match(svg, 'class="axis%-label%-background"[^>]*stroke="#0f172a" stroke%-width="1" stroke%-opacity="0.7"')
  assert_match(svg, 'class="tick%-label%-background"[^>]*stroke="#0f172a" stroke%-width="1" stroke%-opacity="0.8"')
  local scene = fig:to_scene()
  assert_equal(scene.title_backgroundedgealpha, 0.6)
  assert_equal(scene.label_backgroundedgealpha, 0.7)
  assert_equal(scene.tick_backgroundedgealpha, 0.8)
  assert_error("must be <= 1", function()
    local f = plt.figure3d(); f:title("x", { backgroundedgealpha = 2 })
  end)
  assert_error("must be <= 1", function()
    local f = plt.figure3d(); f:axes_label_style({ backgroundedgealpha = 2 })
  end)
  assert_error("must be <= 1", function()
    local f = plt.figure3d(); f:tick_style({ backgroundedgealpha = 2 })
  end)
end)
