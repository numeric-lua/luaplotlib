local plt = require("luaplotlib")

local function surface_fig(opts)
  local fig = plt.figure3d()
  fig:surface({ 0, 1, 2 }, { 0, 1 }, { { 0, 1, 0 }, { 1, 0, 1 } }, opts or {
    wirecolor = "#ff0000", wirealpha = 0.5,
    wirelinestyle = "dashed",
    colcolor = "#0000ff", colalpha = 0.7,
  })
  return fig
end

test("3-D surface wires accept scalar color, alpha, and line style", function()
  local fig = surface_fig()
  local svg = fig:to_svg()
  assert_match(svg, '<line[^>]*stroke="#ff0000" stroke%-width="1" stroke%-dasharray="6 4" stroke%-opacity="0.5"')
  assert_match(svg, '<line[^>]*stroke="#0000ff" stroke%-width="1" stroke%-opacity="0.7"')
  local series = fig:to_scene().series[1]
  assert_equal(series.wirecolor, "#ff0000")
  assert_equal(series.wirealpha, 0.5)
  assert_equal(series.wirelinestyle, "dashed")
  assert_equal(series.colcolor, "#0000ff")
  assert_equal(series.colalpha, 0.7)
  assert_error("wirecolor must be a", function()
    surface_fig({ wirecolor = "123" })
  end)
  assert_error("must be <= 1", function()
    surface_fig({ wirealpha = 2 })
  end)
  assert_error("wirelinestyle must be solid", function()
    surface_fig({ wirelinestyle = "bad" })
  end)
  assert_error("colcolor must be a", function()
    surface_fig({ colcolor = "123" })
  end)
  assert_error("must be <= 1", function()
    surface_fig({ colalpha = 2 })
  end)
end)
