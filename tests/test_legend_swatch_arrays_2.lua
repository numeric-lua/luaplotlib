local plt = require("luaplotlib")

local function legend_fig(opts, polar)
  local fig = plt.figure()
  if polar then
    fig:polar({ 0, 1 }, { 2, 3 }, { label = "line" })
    fig:polar_scatter({ 0, 1 }, { 3, 2 }, { label = "points" })
  else
    fig:plot({ 1, 2 }, { 2, 3 }, { label = "line" })
    fig:scatter({ 1, 2 }, { 3, 2 }, { label = "points" })
    fig:bar({ 1, 2 }, { 2, 2 }, { label = "bars" })
  end
  local options = polar and {
    handlemarkers = { "circle", "diamond" },
    handlemarkerangles = { 0, 30 },
    handlelinestyles = { "dashed", "solid" },
    handlemarkerfillalphas = { 0.9, 0.4 },
    handleedgelinestyles = { "solid", "dashed" },
    handleedgecolor = "#000000",
  } or {
    handlemarkers = { "circle", "diamond", "circle" },
    handlemarkerangles = { 0, 30, 0 },
    handlelinestyles = { "dashed", "solid", "dotted" },
    handlemarkerfillalphas = { 0.9, 0.4, 0.7 },
    handleedgelinestyles = { "solid", "dashed", "dotted" },
    handleedgecolor = "#000000",
  }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:legend(options)
  return fig
end

test("legend swatch arrays control markers, dashes, and fill opacity", function()
  local fig = legend_fig()
  local svg = fig:to_svg()
  assert_match(svg, '<line[^>]*stroke="#1f77b4"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="legend%-swatch%-marker"[^>]*fill%-opacity="0.4"')
  assert_match(svg, 'class="legend%-swatch%-marker"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, '<rect[^>]*stroke%-dasharray="2 3"')
  local style = fig:to_scene().legend_style
  assert_equal(style.handlemarkers[2], "diamond")
  assert_equal(style.handlemarkerangles[2], 30)
  assert_equal(style.handlelinestyles[1], "dashed")
  assert_equal(style.handlemarkerfillalphas[2], 0.4)
  assert_equal(style.handleedgelinestyles[3], "dotted")
  assert_error("one entry per label", function()
    legend_fig({ handlemarkers = { "circle" } })
  end)
  assert_error("one entry per label", function()
    legend_fig({ handlelinestyles = { "solid" } })
  end)
  assert_error("one entry per label", function()
    legend_fig({ handleedgelinestyles = { "solid" } })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    legend_fig({ handlelinestyles = { "bad", "solid", "solid" } })
  end)
  assert_error("must be <= 1", function()
    legend_fig({ handlemarkerfillalphas = { 0.5, 2, 0.5 } })
  end)
end)

test("polar legend swatch arrays are exported and rendered", function()
  local fig = legend_fig(nil, true)
  local svg = fig:to_svg()
  assert_match(svg, '<line[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="legend%-swatch%-marker"[^>]*fill%-opacity="0.4"')
  local style = fig:to_scene().polar.legend
  assert_equal(style.handlemarkers[2], "diamond")
  assert_equal(style.handlemarkerangles[2], 30)
  assert_equal(style.handlemarkerfillalphas[2], 0.4)
  assert_equal(style.handleedgelinestyles[2], "dashed")
end)
