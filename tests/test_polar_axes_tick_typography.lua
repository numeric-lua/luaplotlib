local plt = require("luaplotlib")

local function polar_fig(opts)
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar({ 0, 1 }, { 2, 3 })
  fig:polar_axes_style(opts or {})
  return fig
end

test("polar axes accept per-axis tick sizes, weights, and shared style", function()
  local fig = polar_fig({
    theta_tick_fontsize = 12, r_tick_fontsize = 9,
    theta_tick_weight = "bold", r_tick_weight = "normal",
    tick_fontstyle = "italic",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="theta%-tick"[^>]*font%-size="12"[^>]*font%-weight="bold"[^>]*font%-style="italic"')
  assert_match(svg, 'class="r%-tick"[^>]*font%-size="9"[^>]*font%-style="italic"')
  local style = fig:to_scene().polar_axes_style
  assert_equal(style.theta_tick_fontsize, 12)
  assert_equal(style.r_tick_fontsize, 9)
  assert_equal(style.theta_tick_weight, "bold")
  assert_equal(style.r_tick_weight, "normal")
  assert_equal(style.tick_fontstyle, "italic")
  assert_error("must be >= 0.1", function()
    polar_fig({ theta_tick_fontsize = 0 })
  end)
  assert_error("must be >= 0.1", function()
    polar_fig({ r_tick_fontsize = -1 })
  end)
  assert_error("must be normal or bold", function()
    polar_fig({ theta_tick_weight = "heavy" })
  end)
  assert_error("must be normal or bold", function()
    polar_fig({ r_tick_weight = "heavy" })
  end)
  assert_error("must be normal or italic", function()
    polar_fig({ tick_fontstyle = "oblique" })
  end)
end)
