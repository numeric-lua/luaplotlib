local plt = require("luaplotlib")

test("Cartesian title, axis labels, and tick boxes accept outline opacity", function()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 2, 3 })
  fig:title("T", {
    backgroundcolor = "#ffffff", backgroundedgecolor = "#0f172a",
    backgroundedgealpha = 0.6,
  })
  fig:xlabel("x", {
    backgroundcolor = "#ffffff", backgroundedgecolor = "#0f172a",
    backgroundedgealpha = 0.7,
  })
  fig:ylabel("y", {
    backgroundcolor = "#ffffff", backgroundedgecolor = "#0f172a",
    backgroundedgealpha = 0.8,
  })
  fig:tick_label_style({
    backgroundcolor = "#ffffff", backgroundedgecolor = "#0f172a",
    backgroundedgealpha = 0.5,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="title%-background"[^>]*stroke="#0f172a" stroke%-width="1" stroke%-opacity="0.6"')
  assert_match(svg, 'class="xlabel%-background"[^>]*stroke="#0f172a" stroke%-width="1" stroke%-opacity="0.7"')
  assert_match(svg, 'class="ylabel%-background"[^>]*stroke="#0f172a" stroke%-width="1" stroke%-opacity="0.8"')
  assert_match(svg, 'class="tick%-label%-background"[^>]*stroke="#0f172a" stroke%-width="1" stroke%-opacity="0.5"')
  local scene = fig:to_scene()
  assert_equal(scene.title_backgroundedgealpha, 0.6)
  assert_equal(scene.xlabel_backgroundedgealpha, 0.7)
  assert_equal(scene.ylabel_backgroundedgealpha, 0.8)
  assert_equal(scene.ticklabel_backgroundedgealpha, 0.5)
  assert_error("must be <= 1", function()
    local f = plt.figure(); f:title("x", { backgroundedgealpha = 2 })
  end)
  assert_error("must be <= 1", function()
    local f = plt.figure(); f:xlabel("x", { backgroundedgealpha = 2 })
  end)
  assert_error("must be <= 1", function()
    local f = plt.figure(); f:ylabel("y", { backgroundedgealpha = 2 })
  end)
  assert_error("must be <= 1", function()
    local f = plt.figure(); f:tick_label_style({ backgroundedgealpha = 2 })
  end)
end)

test("polar tick boxes accept outline opacity", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar({ 0, 1 }, { 2, 3 })
  fig:polar_axes_style({
    tick_backgroundcolor = "#ffffff",
    tick_backgroundedgecolor = "#0f172a",
    tick_backgroundedgewidth = 2,
    tick_backgroundedgealpha = 0.65,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="theta%-tick%-background"[^>]*stroke="#0f172a" stroke%-width="2" stroke%-opacity="0.65"')
  assert_match(svg, 'class="r%-tick%-background"[^>]*stroke="#0f172a" stroke%-width="2" stroke%-opacity="0.65"')
  local style = fig:to_scene().polar_axes_style
  assert_equal(style.tick_backgroundedgealpha, 0.65)
  assert_error("must be <= 1", function()
    fig:polar_axes_style({ tick_backgroundedgealpha = 2 })
  end)
end)

test("polar title box accepts outline opacity", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar({ 0, 1 }, { 2, 3 })
  fig:title("P", {
    backgroundcolor = "#ffffff", backgroundedgecolor = "#0f172a",
    backgroundedgealpha = 0.75,
  })
  assert_match(fig:to_svg(), 'class="title%-background"[^>]*stroke="#0f172a" stroke%-width="1" stroke%-opacity="0.75"')
  assert_equal(fig:to_scene().title_backgroundedgealpha, 0.75)
end)
