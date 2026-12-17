local plt = require("luaplotlib")

local function polar_fig(opts)
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar({ 0, 1 }, { 2, 3 })
  fig:polar_axes_style(opts or {})
  return fig
end

test("polar frame and tick halos accept per-axis overrides", function()
  local fig = polar_fig({
    frame_alpha = 0.6,
    tick_haloalpha = 0.5,
    theta_tick_halocolor = "#ff0000", theta_tick_halowidth = 1,
    r_tick_halocolor = "#0000ff", r_tick_halowidth = 3,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-frame"[^>]*stroke%-opacity="0.6"')
  assert_match(svg, 'class="theta%-tick"[^>]*paint%-order="stroke" stroke="#ff0000" stroke%-width="1" stroke%-opacity="0.5"')
  assert_match(svg, 'class="r%-tick"[^>]*paint%-order="stroke" stroke="#0000ff" stroke%-width="3" stroke%-linejoin="round" stroke%-opacity="0.5"')
  local style = fig:to_scene().polar_axes_style
  assert_equal(style.frame_alpha, 0.6)
  assert_equal(style.theta_tick_halocolor, "#ff0000")
  assert_equal(style.r_tick_halocolor, "#0000ff")
  assert_equal(style.theta_tick_halowidth, 1)
  assert_equal(style.r_tick_halowidth, 3)
  assert_error("must be <= 1", function()
    polar_fig({ frame_alpha = 2 })
  end)
  assert_error("must be a #RGB", function()
    polar_fig({ theta_tick_halocolor = "123" })
  end)
  assert_error("must be a #RGB", function()
    polar_fig({ r_tick_halocolor = "123" })
  end)
  assert_error("must be >= 0", function()
    polar_fig({ theta_tick_halowidth = -1 })
  end)
  assert_error("must be >= 0", function()
    polar_fig({ r_tick_halowidth = -1 })
  end)
end)

test("polar radial halo width override uses the default white color", function()
  local fig = polar_fig({ r_tick_halowidth = 4 })
  assert_match(fig:to_svg(), 'class="r%-tick"[^>]*stroke="#ffffff" stroke%-width="4"')
end)
