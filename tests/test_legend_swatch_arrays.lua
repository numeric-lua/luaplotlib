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
  local options = {
    handlecolors = polar and { "#111111", "#222222" } or
      { "#111111", "#222222", "#333333" },
    handleedgecolors = polar and { "#aaaaaa", "#bbbbbb" } or
      { "#aaaaaa", "#bbbbbb", "#cccccc" },
    handlemarkersizes = polar and { 3, 5 } or { 3, 5, 7 },
    handlelinewidths = polar and { 1, 3 } or { 1, 3, 5 },
    handleheights = polar and { 4, 6 } or { 4, 6, 8 },
  }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:legend(options)
  return fig
end

test("legend swatch style arrays vary per entry", function()
  local fig = legend_fig()
  local svg = fig:to_svg()
  assert_match(svg, '<line[^>]*stroke="#111111" stroke%-width="1"')
  assert_match(svg, '<circle[^>]*r="5" fill="#222222" stroke="#bbbbbb"')
  assert_match(svg, '<rect[^>]*height="8" rx="1" fill="#333333" stroke="#cccccc"')
  local style = fig:to_scene().legend_style
  assert_equal(style.handlecolors[2], "#222222")
  assert_equal(style.handleedgecolors[3], "#cccccc")
  assert_equal(style.handlemarkersizes[2], 5)
  assert_equal(style.handlelinewidths[1], 1)
  assert_equal(style.handleheights[3], 8)
  assert_error("one entry per label", function()
    legend_fig({ handlecolors = { "#111111" } })
  end)
  assert_error("one entry per label", function()
    legend_fig({ handleedgecolors = { "#aaaaaa" } })
  end)
  assert_error("one entry per label", function()
    legend_fig({ handlemarkersizes = { 3 } })
  end)
  assert_error("one entry per label", function()
    legend_fig({ handlelinewidths = { 1 } })
  end)
  assert_error("one entry per label", function()
    legend_fig({ handleheights = { 4 } })
  end)
  assert_error("must be >= 0", function()
    legend_fig({ handlemarkersizes = { 3, -1, 7 } })
  end)
  assert_error("must be a #RGB", function()
    legend_fig({ handlecolors = { "#111111", "123", "#333333" } })
  end)
end)

test("polar legend swatch style arrays are exported and rendered", function()
  local fig = legend_fig(nil, true)
  local svg = fig:to_svg()
  assert_match(svg, '<line[^>]*stroke="#111111" stroke%-width="1"')
  assert_match(svg, '<circle[^>]*r="5" fill="#222222" stroke="#bbbbbb"')
  local style = fig:to_scene().polar.legend
  assert_equal(style.handlecolors[2], "#222222")
  assert_equal(style.handlemarkersizes[2], 5)
  assert_equal(style.handlelinewidths[1], 1)
  assert_equal(style.handleheights[2], 6)
end)
