local plt = require("luaplotlib")

local function stream_fig(opts)
  local fig = plt.figure({ width = 480, height = 480 })
  local theta, r = { 0, math.pi / 2, math.pi, 3 * math.pi / 2 }, { 1, 4 }
  local u = { { 1, 1, 1, 1 }, { 1, 1, 1, 1 } }
  local v = { { 1, 1, 1, 1 }, { 1, 1, 1, 1 } }
  local options = { density = 0.5, max_lines = 4, max_points = 200 }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:polar_streamplot(theta, r, u, v, options)
  return fig
end

test("polar streamplot arrows accept independent styles", function()
  local fig = stream_fig({
    arrowcolor = "#ff0000", arrowalpha = 0.6, headwidth = 0.8,
    headedgecolor = "#0f172a", headedgewidth = 2,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-stream%-arrow"[^>]*fill="#ff0000" fill%-opacity="0.6" stroke="#0f172a" stroke%-width="2" stroke%-opacity="0.6"')
  local style = fig:to_scene().polar.series[1].style
  assert_equal(style.arrowcolor, "#ff0000")
  assert_equal(style.arrowalpha, 0.6)
  assert_equal(style.headwidth, 0.8)
  assert_equal(style.headedgecolor, "#0f172a")
  assert_equal(style.headedgewidth, 2)
  assert_error("arrowcolor must be a", function()
    stream_fig({ arrowcolor = "123" })
  end)
  assert_error("must be <= 1", function()
    stream_fig({ arrowalpha = 2 })
  end)
  assert_error("must be >= 0", function()
    stream_fig({ headwidth = -1 })
  end)
  assert_error("headedgecolor must be a", function()
    stream_fig({ headedgecolor = "123" })
  end)
  assert_error("must be >= 0", function()
    stream_fig({ headedgewidth = -1 })
  end)
end)
