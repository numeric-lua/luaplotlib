local plt = require("luaplotlib")

local function stem_fig(opts)
  local fig = plt.figure()
  fig:stem({ 1, 2, 3 }, { 2, -1, 3 }, opts or {})
  return fig
end

test("stem baseline is opt-in and fully styleable", function()
  local hidden = stem_fig()
  assert_not_contains(hidden:to_svg(), 'class="stem-baseline"')
  local fig = stem_fig({
    showbaseline = true, baselinecolor = "#ff0000",
    baselinelinewidth = 3, baselinelinestyle = "dotted",
    baselinealpha = 0.4,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="stem%-baseline"[^>]*stroke="#ff0000" stroke%-width="3"')
  assert_match(svg, 'class="stem%-baseline"[^>]*stroke%-dasharray="1.5 3"')
  assert_match(svg, 'class="stem%-baseline"[^>]*stroke%-opacity="0.4"')
  local scene = fig:to_scene().series[1]
  assert_equal(scene.showbaseline, true)
  assert_equal(scene.baselinecolor, "#ff0000")
  assert_equal(scene.baselinelinewidth, 3)
  assert_equal(scene.baselinelinestyle, "dotted")
  assert_equal(scene.baselinealpha, 0.4)
  assert_error("showbaseline must be a boolean", function()
    stem_fig({ showbaseline = "yes" })
  end)
  assert_error("baselinecolor must be a", function()
    stem_fig({ baselinecolor = "123" })
  end)
  assert_error("baselinelinewidth must be >= 0", function()
    stem_fig({ baselinelinewidth = -1 })
  end)
  assert_error("must be solid", function()
    stem_fig({ baselinelinestyle = "wavy" })
  end)
  assert_error("baselinealpha must be <= 1", function()
    stem_fig({ baselinealpha = 2 })
  end)
end)

test("horizontal stem baseline spans the plot height", function()
  local fig = plt.figure()
  fig:stem({ 1, 2, 3 }, { 2, -1, 3 }, {
    orientation = "horizontal", showbaseline = true,
    baselinecolor = "#0f766e", baselinelinestyle = "solid",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="stem%-baseline"[^>]*stroke="#0f766e"')
  assert_not_contains(svg, 'class="stem-baseline"[^>]*stroke-dasharray')
  assert_equal(fig:to_scene().series[1].baselinelinestyle, "solid")
end)
