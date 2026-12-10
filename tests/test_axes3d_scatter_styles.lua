local plt = require("luaplotlib")

local function scatter_fig(opts)
  local fig = plt.figure3d()
  fig:scatter({ 0, 1, 2 }, { 0, 1, 2 }, { 0, 1, 2 }, opts or {})
  return fig
end

test("3-D scatter accepts per-point outline, angle, and opacity arrays", function()
  local fig = scatter_fig({
    marker = "square",
    edgecolors = { "#ff0000", "#00ff00", "#0000ff" },
    edgewidth = { 1, 2, 3 },
    edgealphas = { 0.3, 0.6, 0.9 },
    fillalphas = { 0.2, 0.5, 0.8 },
    markerangles = { 0, 15, 30 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="scatter3d%-marker"[^>]*stroke="#ff0000" stroke%-width="1" stroke%-opacity="0.3"')
  assert_match(svg, 'class="scatter3d%-marker"[^>]*stroke="#0000ff" stroke%-width="3" stroke%-opacity="0.9"')
  assert_match(svg, 'class="scatter3d%-marker"[^>]*fill%-opacity="0.2"')
  assert_match(svg, 'rotate%(30 ')
  local scene = fig:to_scene().series[1]
  assert_equal(scene.edgewidths[2], 2)
  assert_equal(scene.edgealphas[1], 0.3)
  assert_equal(scene.fillalphas[3], 0.8)
  assert_equal(scene.markerangles[2], 15)
  assert_error("one entry per point", function()
    scatter_fig({ edgewidth = { 1 } })
  end)
  assert_error("one entry per point", function()
    scatter_fig({ markerangles = { 0 } })
  end)
  assert_error("one entry per point", function()
    scatter_fig({ edgealphas = { 0.5 } })
  end)
  assert_error("one entry per point", function()
    scatter_fig({ fillalphas = { 0.5 } })
  end)
  assert_error("must be in %[0, 1%]", function()
    scatter_fig({ edgealphas = { 0.5, 2, 0.5 } })
  end)
  assert_error("must be in %[0, 1%]", function()
    scatter_fig({ fillalphas = { 0.5, 2, 0.5 } })
  end)
end)
