local plt = require("luaplotlib")

local function box_fig(opts)
  local fig = plt.figure()
  fig:boxplot({
    { 1, 2, 3, 4, 40 }, { 2, 3, 4, 5, 50 }, { 3, 4, 5, 6, 60 },
  }, opts or {})
  return fig
end

test("boxplot fliers accept edge, opacity, and angle arrays", function()
  local fig = box_fig({
    flier_edgecolors = { "#ff0000", "#00ff00", "#0000ff" },
    flier_edgewidth = { 1, 2, 3 },
    flier_alphas = { 0.3, 0.6, 0.9 },
    flier_markerangles = { 0, 15, 30 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="box%-outlier"[^>]*stroke="#ff0000" stroke%-width="1" stroke%-opacity="0.3"')
  assert_match(svg, 'class="box%-outlier"[^>]*stroke="#00ff00" stroke%-width="2" stroke%-opacity="0.6"')
  assert_match(svg, 'class="box%-outlier"[^>]*stroke="#0000ff" stroke%-width="3" stroke%-opacity="0.9"')
  assert_match(svg, 'class="box%-outlier"[^>]*fill%-opacity="0.3"')
  assert_match(svg, 'rotate%(30 ')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].flier_edgecolor, "#ff0000")
  assert_equal(scene.series[2].flier_edgewidth, 2)
  assert_equal(scene.series[3].flier_alpha, 0.9)
  assert_equal(scene.series[2].flier_markerangle, 15)
  assert_error("must match the number of samples", function()
    box_fig({ flier_edgecolors = { "#ffffff" } })
  end)
  assert_error("flier_edgewidth must be >= 0", function()
    box_fig({ flier_edgewidth = -1 })
  end)
  assert_error("must be <= 1", function()
    box_fig({ flier_alphas = { 0.5, 2, 0.5 } })
  end)
  assert_error("must match the number of samples", function()
    box_fig({ flier_markerangles = { 0 } })
  end)
end)
