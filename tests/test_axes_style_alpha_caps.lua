local plt = require("luaplotlib")

local function axes_fig(opts)
  local fig = plt.figure()
  fig:plot({ 1, 2, 3 }, { 2, 3, 2 })
  fig:minorticks(true)
  fig:axes_style(opts or {})
  return fig
end

test("Cartesian spines and ticks accept alpha and cap styles", function()
  local fig = axes_fig({
    spinealpha = 0.6, tickalpha = 0.7, minortickalpha = 0.5,
    tickcapstyle = "round", minortickcapstyle = "square",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="spine"[^>]*stroke%-opacity="0.6"')
  assert_match(svg, 'class="tick%-mark"[^>]*stroke%-linecap="round" stroke%-opacity="0.7"')
  assert_match(svg, 'class="minor%-tick%-mark"[^>]*stroke%-linecap="square" stroke%-opacity="0.5"')
  local style = fig:to_scene().axes_style
  assert_equal(style.spinealpha, 0.6)
  assert_equal(style.tickalpha, 0.7)
  assert_equal(style.minortickalpha, 0.5)
  assert_equal(style.tickcapstyle, "round")
  assert_equal(style.minortickcapstyle, "square")
  assert_error("must be <= 1", function()
    axes_fig({ spinealpha = 2 })
  end)
  assert_error("must be <= 1", function()
    axes_fig({ tickalpha = 2 })
  end)
  assert_error("must be <= 1", function()
    axes_fig({ minortickalpha = 2 })
  end)
  assert_error("must be round, butt, or square", function()
    axes_fig({ tickcapstyle = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    axes_fig({ minortickcapstyle = "bad" })
  end)
end)
