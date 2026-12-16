local plt = require("luaplotlib")

local function polar_fig(opts)
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar({ 0, 1 }, { 2, 3 })
  fig:polar_axes_style(opts or {})
  return fig
end

test("polar axes ticks accept per-axis color and opacity", function()
  local fig = polar_fig({
    theta_tick_color = "#ff0000", r_tick_color = "#0000ff",
    tick_alpha = 0.9, theta_tick_alpha = 0.6, r_tick_alpha = 0.8,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="theta%-tick"[^>]*fill="#ff0000"[^>]*fill%-opacity="0.6"')
  assert_match(svg, 'class="r%-tick"[^>]*fill="#0000ff"[^>]*fill%-opacity="0.8"')
  local style = fig:to_scene().polar_axes_style
  assert_equal(style.theta_tick_color, "#ff0000")
  assert_equal(style.r_tick_color, "#0000ff")
  assert_equal(style.tick_alpha, 0.9)
  assert_equal(style.theta_tick_alpha, 0.6)
  assert_equal(style.r_tick_alpha, 0.8)
  assert_error("theta_tick_color must be a", function()
    polar_fig({ theta_tick_color = "123" })
  end)
  assert_error("r_tick_color must be a", function()
    polar_fig({ r_tick_color = "123" })
  end)
  assert_error("must be <= 1", function()
    polar_fig({ tick_alpha = 2 })
  end)
  assert_error("must be <= 1", function()
    polar_fig({ theta_tick_alpha = 2 })
  end)
  assert_error("must be <= 1", function()
    polar_fig({ r_tick_alpha = 2 })
  end)
end)

test("polar shared tick alpha applies to both tick sets", function()
  local fig = polar_fig({ tick_alpha = 0.5, theta_tick_color = "#111111",
    r_tick_color = "#222222" })
  local svg = fig:to_svg()
  assert_match(svg, 'class="theta%-tick"[^>]*fill="#111111"[^>]*fill%-opacity="0.5"')
  assert_match(svg, 'class="r%-tick"[^>]*fill="#222222"[^>]*fill%-opacity="0.5"')
end)
