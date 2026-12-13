local plt = require("luaplotlib")

local function cart_fig(opts)
  local fig = plt.figure()
  fig:scatter({ 1, 2 }, { 10, 20 })
  fig:tick_label_style(opts or {
    halocolor = "#fff7ed", halowidth = 3, haloalpha = 0.8,
  })
  return fig
end

test("Cartesian tick labels accept text halos", function()
  local fig = cart_fig()
  local svg = fig:to_svg()
  assert_match(svg, 'class="tick%-label"[^>]*paint%-order="stroke" stroke="#fff7ed" stroke%-width="3" stroke%-opacity="0.8"')
  local scene = fig:to_scene()
  assert_equal(scene.ticklabel_halocolor, "#fff7ed")
  assert_equal(scene.ticklabel_halowidth, 3)
  assert_equal(scene.ticklabel_haloalpha, 0.8)
  assert_error("halocolor must be a", function()
    cart_fig({ halocolor = "123" })
  end)
  assert_error("must be >= 0", function()
    cart_fig({ halowidth = -1 })
  end)
  assert_error("must be <= 1", function()
    cart_fig({ haloalpha = 2 })
  end)
end)

test("polar tick labels accept text halos", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_scatter({ 0, 1, 2 }, { 2, 3, 4 })
  fig:polar_axes_style({
    tick_halocolor = "#ecfdf5", tick_halowidth = 2, tick_haloalpha = 0.7,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="theta%-tick"[^>]*paint%-order="stroke" stroke="#ecfdf5" stroke%-width="2" stroke%-opacity="0.7"')
  assert_match(svg, 'class="r%-tick"[^>]*paint%-order="stroke" stroke="#ecfdf5" stroke%-width="2"[^>]*stroke%-opacity="0.7"')
  local scene = fig:to_scene().polar_axes_style
  assert_equal(scene.tick_halocolor, "#ecfdf5")
  assert_equal(scene.tick_halowidth, 2)
  assert_equal(scene.tick_haloalpha, 0.7)
  assert_error("tick_halocolor must be a", function()
    fig:polar_axes_style({ tick_halocolor = "123" })
  end)
  assert_error("must be >= 0", function()
    fig:polar_axes_style({ tick_halowidth = -1 })
  end)
  assert_error("must be <= 1", function()
    fig:polar_axes_style({ tick_haloalpha = 2 })
  end)
end)
