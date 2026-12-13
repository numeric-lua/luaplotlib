local plt = require("luaplotlib")

local function quiver_fig(opts)
  local fig = plt.figure()
  local options = {
    headedgecolors = { "#ff0000", "#00ff00", "#0000ff" },
    headedgewidth = { 1, 2, 3 },
  }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:quiver({ 1, 2, 3 }, { 1, 2, 3 }, { 1, 1, 1 }, { 1, 1, 1 }, options)
  return fig
end

test("quiver head and shaft accept independent opacity controls", function()
  local fig = quiver_fig({
    shaftalphas = { 0.3, 0.6, 0.9 },
    headfillalpha = 0.8, headfillalphas = { 0.2, 0.4, 0.6 },
    headedgealpha = 0.7, headedgealphas = { 0.5, 0.75, 1 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="quiver%-shaft"[^>]*stroke%-opacity="0.3"')
  assert_match(svg, 'class="quiver%-head"[^>]*fill%-opacity="0.2"')
  assert_match(svg, 'class="quiver%-head"[^>]*stroke="#ff0000" stroke%-width="1" stroke%-opacity="0.5"')
  assert_match(svg, 'class="quiver%-head"[^>]*fill%-opacity="0.6"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.shaftalphas[2], 0.6)
  assert_equal(style.headfillalpha, 0.8)
  assert_equal(style.headfillalphas[3], 0.6)
  assert_equal(style.headedgealpha, 0.7)
  assert_equal(style.headedgealphas[2], 0.75)
  assert_error("must match the number of vectors", function()
    quiver_fig({ shaftalphas = { 0.5 } })
  end)
  assert_error("must match the number of vectors", function()
    quiver_fig({ headfillalphas = { 0.5 } })
  end)
  assert_error("must match the number of vectors", function()
    quiver_fig({ headedgealphas = { 0.5 } })
  end)
  assert_error("must be <= 1", function()
    quiver_fig({ headfillalpha = 2 })
  end)
  assert_error("must be <= 1", function()
    quiver_fig({ headedgealpha = 2 })
  end)
end)
