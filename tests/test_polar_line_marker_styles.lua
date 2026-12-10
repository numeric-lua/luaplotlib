local plt = require("luaplotlib")

local function polar_fig(opts)
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar({ 0, 1, 2 }, { 2, 3, 4 }, opts or {})
  return fig
end

test("polar lines accept per-point marker shape, size, outline, and rotation", function()
  local fig = polar_fig({
    markers = { "square", "diamond", "triangle" },
    markersize = { 3, 4, 5 },
    markeredgecolors = { "#ff0000", "#00ff00", "#0000ff" },
    markeredgewidths = { 1, 2, 3 },
    markerangles = { 0, 15, 30 },
  })
  local svg = fig:to_svg()
  assert_match(svg, '<rect class="marker"[^>]*stroke="#ff0000" stroke%-width="1"')
  assert_match(svg, 'class="marker"[^>]*stroke="#0000ff" stroke%-width="3"')
  assert_match(svg, '<polygon class="marker"')
  assert_match(svg, 'rotate%(30 ')
  local style = fig:to_scene().polar.series[1].style
  assert_equal(style.markers[2], "diamond")
  assert_equal(style.markersizes[3], 5)
  assert_equal(style.markeredgecolors[1], "#ff0000")
  assert_equal(style.markeredgewidths[2], 2)
  assert_equal(style.markerangles[3], 30)
  assert_error("must match the number of points", function()
    polar_fig({ markers = { "circle" } })
  end)
  assert_error("must match the number of points", function()
    polar_fig({ markersize = { 3 } })
  end)
  assert_error("must match the number of points", function()
    polar_fig({ markerangles = { 0 } })
  end)
  assert_error("must match the number of points", function()
    polar_fig({ markeredgecolors = { "#ffffff" } })
  end)
  assert_error("must match the number of points", function()
    polar_fig({ markeredgewidths = { 1 } })
  end)
end)
