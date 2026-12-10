local plt = require("luaplotlib")

local function line_fig(opts)
  local fig = plt.figure3d()
  fig:plot({ 0, 1, 2 }, { 0, 1, 2 }, { 0, 1, 2 }, opts or {})
  return fig
end

test("3-D line markers accept per-point size, outline, and rotation styles", function()
  local fig = line_fig({
    markers = { "square", "square", "square" },
    markersize = 3,
    sizes = { 4, 5, 6 },
    markeredgecolors = { "#ff0000", "#00ff00", "#0000ff" },
    markeredgewidths = { 1, 2, 3 },
    markeredgealphas = { 0.3, 0.6, 0.9 },
    markerangles = { 0, 15, 30 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="line3d%-marker"[^>]*width="8" height="8"')
  assert_match(svg, 'class="line3d%-marker"[^>]*stroke="#ff0000" stroke%-width="1" stroke%-opacity="0.3"')
  assert_match(svg, 'class="line3d%-marker"[^>]*stroke="#0000ff" stroke%-width="3" stroke%-opacity="0.9"')
  assert_match(svg, 'rotate%(30 ')
  local scene = fig:to_scene().series[1]
  assert_equal(scene.sizes, nil)
  assert_equal(scene.markersizes[2], 5)
  assert_equal(scene.markeredgecolors[1], "#ff0000")
  assert_equal(scene.markeredgewidths[3], 3)
  assert_equal(scene.markeredgealphas[2], 0.6)
  assert_equal(scene.markerangles[3], 30)
  assert_error("one entry per point", function()
    line_fig({ sizes = { 3 } })
  end)
  assert_error("one entry per point", function()
    line_fig({ markeredgecolors = { "#ffffff" } })
  end)
  assert_error("one entry per point", function()
    line_fig({ markeredgewidths = { 1 } })
  end)
  assert_error("one entry per point", function()
    line_fig({ markeredgealphas = { 0.5 } })
  end)
  assert_error("one entry per point", function()
    line_fig({ markerangles = { 0 } })
  end)
  assert_error("must be in %[0, 1%]", function()
    line_fig({ markeredgealphas = { 0.5, 2, 0.5 } })
  end)
end)
