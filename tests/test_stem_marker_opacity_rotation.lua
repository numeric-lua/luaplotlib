local plt = require("luaplotlib")

local function stem_fig(opts)
  local fig = plt.figure()
  local options = { marker = "square" }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:stem({ 1, 2, 3 }, { 2, 3, 4 }, options)
  return fig
end

test("stem markers accept outline/fill opacity and rotation arrays", function()
  local fig = stem_fig({
    markeredgecolors = { "#ff0000", "#00ff00", "#0000ff" },
    markeredgewidth = { 1, 2, 3 },
    markeredgealphas = { 0.3, 0.6, 0.9 },
    markerfillalphas = { 0.2, 0.5, 0.8 },
    markerangles = { 0, 15, 30 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="stem%-marker"[^>]*stroke="#ff0000" stroke%-width="1" stroke%-opacity="0.3"')
  assert_match(svg, 'class="stem%-marker"[^>]*stroke="#0000ff" stroke%-width="3" stroke%-opacity="0.9"')
  assert_match(svg, 'class="stem%-marker"[^>]*fill%-opacity="0.2"')
  assert_match(svg, 'rotate%(30 ')
  local style = fig:to_scene().series[1].style
  assert_equal(style.markeredgealphas[1], 0.3)
  assert_equal(style.markerfillalphas[3], 0.8)
  assert_equal(style.markerangles[2], 15)
  assert_equal(style.markeredgewidths[3], 3)
  assert_error("must match the number of points", function()
    stem_fig({ markeredgealphas = { 0.5 } })
  end)
  assert_error("must match the number of points", function()
    stem_fig({ markerfillalphas = { 0.5 } })
  end)
  assert_error("must match the number of points", function()
    stem_fig({ markerangles = { 0 } })
  end)
  assert_error("must be <= 1", function()
    stem_fig({ markeredgealpha = 2 })
  end)
  assert_error("must be <= 1", function()
    stem_fig({ markerfillalpha = 2 })
  end)
end)
