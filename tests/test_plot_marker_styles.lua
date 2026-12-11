local plt = require("luaplotlib")

local function plot_fig(opts)
  local fig = plt.figure()
  local options = { marker = "square" }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:plot({ 1, 2, 3, 4 }, { 2, 4, 3, 5 }, options)
  return fig
end

test("plot markers accept per-point shape, size, rotation, and opacity", function()
  local fig = plot_fig({
    markers = { "square", "diamond", "triangle", "square" },
    markersizes = { 3, 4, 5, 6 },
    markerangles = { 0, 15, 30, 45 },
    markerfillalphas = { 0.2, 0.4, 0.6, 0.8 },
    markeredgealphas = { 0.3, 0.6, 0.9, 1 },
    markeredgecolor = "#ff0000",
  })
  local svg = fig:to_svg()
  assert_match(svg, '<rect class="marker"[^>]*width="6" height="6"')
  assert_match(svg, '<polygon class="marker"')
  assert_match(svg, 'class="marker"[^>]*stroke="#ff0000" stroke%-width="1" stroke%-opacity="0.3"')
  assert_match(svg, 'class="marker"[^>]*fill%-opacity="0.2"')
  assert_match(svg, 'rotate%(45 ')
  local style = fig:to_scene().series[1].style
  assert_equal(style.markers[2], "diamond")
  assert_equal(style.markersizes[3], 5)
  assert_equal(style.markerangles[2], 15)
  assert_equal(style.markerfillalphas[4], 0.8)
  assert_equal(style.markeredgealphas[3], 0.9)
  assert_error("must match the number of points", function()
    plot_fig({ markers = { "circle" } })
  end)
  assert_error("must match the number of points", function()
    plot_fig({ markersizes = { 3 } })
  end)
  assert_error("must match the number of points", function()
    plot_fig({ markerangles = { 0 } })
  end)
  assert_error("must match the number of points", function()
    plot_fig({ markerfillalphas = { 0.5 } })
  end)
  assert_error("must match the number of points", function()
    plot_fig({ markeredgealphas = { 0.5 } })
  end)
end)
