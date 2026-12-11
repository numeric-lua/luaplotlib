local plt = require("luaplotlib")

local function ecdf_fig(opts)
  local fig = plt.figure()
  local options = { marker = "square" }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:ecdf({ 3, 1, 2, 4 }, options)
  return fig
end

test("ecdf markers accept opacity and scalar rotation", function()
  local fig = ecdf_fig({
    markeredgecolor = "#ff0000",
    markeredgealpha = 0.8, markeredgealphas = { 0.3, 0.6, 0.9, 1 },
    markerfillalpha = 0.7, markerfillalphas = { 0.2, 0.4, 0.6, 0.8 },
    markerangle = 15,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="marker"[^>]*stroke="#ff0000" stroke%-width="1" stroke%-opacity="0.3"')
  assert_match(svg, 'class="marker"[^>]*fill%-opacity="0.2"')
  assert_match(svg, 'rotate%(15 ')
  local style = fig:to_scene().series[1].style
  assert_equal(style.markeredgealpha, 0.8)
  assert_equal(style.markeredgealphas[2], 0.6)
  assert_equal(style.markerfillalpha, 0.7)
  assert_equal(style.markerfillalphas[3], 0.6)
  assert_equal(style.markerangle, 15)
  assert_error("must be <= 1", function()
    ecdf_fig({ markeredgealpha = 2 })
  end)
  assert_error("must be <= 1", function()
    ecdf_fig({ markerfillalpha = 2 })
  end)
  assert_error("must match the number of points", function()
    ecdf_fig({ markeredgealphas = { 0.5 } })
  end)
  assert_error("must match the number of points", function()
    ecdf_fig({ markerfillalphas = { 0.5 } })
  end)
  assert_error("markerangle must be a number", function()
    ecdf_fig({ markerangle = "x" })
  end)
end)
