local plt = require("luaplotlib")

local function error_fig(opts)
  local fig = plt.figure({ width = 480, height = 480 })
  local options = { marker = "square", markeredgecolor = "#ff0000" }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:polar_errorbar({ 0, 1, 2 }, { 2, 3, 4 }, { 0.2, 0.2, 0.2 }, options)
  return fig
end

test("polar errorbar markers accept outline/fill opacity and rotation", function()
  local fig = error_fig({
    markeredgealpha = 0.8, markeredgealphas = { 0.3, 0.6, 0.9 },
    markerfillalpha = 0.7, markerfillalphas = { 0.2, 0.5, 0.8 },
    markerangles = { 0, 15, 30 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="marker"[^>]*stroke="#ff0000" stroke%-width="1" stroke%-opacity="0.3"')
  assert_match(svg, 'class="marker"[^>]*stroke="#ff0000" stroke%-width="1" stroke%-opacity="0.9"')
  assert_match(svg, 'class="marker"[^>]*fill%-opacity="0.2"')
  assert_match(svg, 'rotate%(30 ')
  local style = fig:to_scene().polar.series[1].style
  assert_equal(style.markeredgealpha, 0.8)
  assert_equal(style.markeredgealphas[2], 0.6)
  assert_equal(style.markerfillalpha, 0.7)
  assert_equal(style.markerfillalphas[3], 0.8)
  assert_equal(style.markerangles[2], 15)
  assert_error("must match the number of points", function()
    error_fig({ markeredgealphas = { 0.5 } })
  end)
  assert_error("must match the number of points", function()
    error_fig({ markerfillalphas = { 0.5 } })
  end)
  assert_error("must match the number of points", function()
    error_fig({ markerangles = { 0 } })
  end)
  assert_error("must be <= 1", function()
    error_fig({ markeredgealpha = 2 })
  end)
  assert_error("must be <= 1", function()
    error_fig({ markerfillalpha = 2 })
  end)
end)
