local plt = require("luaplotlib")

local function fill_fig(opts)
  local fig = plt.figure()
  fig:fill_between({ 1, 2, 3 }, { 0, 1, 0 }, { 2, 3, 2 }, opts or {})
  return fig
end

test("fill_between accepts boundary line styling", function()
  local hidden = fill_fig()
  local hidden_polygon = hidden:to_svg():match('<polygon class="fill%-between"[^>]*/>')
  assert_contains(hidden_polygon, 'stroke-width="0"')

  local fig = fill_fig({
    showline = true, linecolor = "#ff0000", linewidth = 3,
    linestyle = "dashed", linealpha = 0.4,
  })
  local svg = fig:to_svg()
  assert_match(svg,
    '<polygon class="fill%-between"[^>]*stroke="#ff0000" stroke%-width="3"')
  assert_match(svg, '<polygon class="fill%-between"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, '<polygon class="fill%-between"[^>]*stroke%-opacity="0.4"')
  local scene = fig:to_scene().series[1]
  assert_equal(scene.showline, true)
  assert_equal(scene.linecolor, "#ff0000")
  assert_equal(scene.linewidth, 3)
  assert_equal(scene.linestyle, "dashed")
  assert_equal(scene.linealpha, 0.4)
  assert_error("showline must be a boolean", function()
    fill_fig({ showline = "yes" })
  end)
  assert_error("linecolor must be a", function()
    fill_fig({ linecolor = "123" })
  end)
  assert_error("linewidth must be >= 0", function()
    fill_fig({ linewidth = -1 })
  end)
  assert_error("must be solid", function()
    fill_fig({ linestyle = "wavy" })
  end)
  assert_error("linealpha must be <= 1", function()
    fill_fig({ linealpha = 2 })
  end)
end)

test("fill_betweenx supports hiding and styling its outline", function()
  local fig = plt.figure()
  fig:fill_betweenx({ 1, 2, 3 }, { 0, 1, 0 }, { 2, 3, 2 }, {
    showline = false, linewidth = 4,
  })
  assert_match(fig:to_svg(),
    '<polygon class="fill%-betweenx"[^>]*stroke%-width="0"')
  assert_equal(fig:to_scene().series[1].showline, false)

  fig = plt.figure()
  fig:fill_betweenx({ 1, 2, 3 }, { 0, 1, 0 }, { 2, 3, 2 }, {
    linecolor = "#0f766e", linewidth = 2, linestyle = "dotted",
  })
  assert_match(fig:to_svg(),
    '<polygon class="fill%-betweenx"[^>]*stroke="#0f766e" stroke%-width="2" stroke%-dasharray="2 3"')
end)
