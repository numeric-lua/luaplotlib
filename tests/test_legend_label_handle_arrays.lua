local plt = require("luaplotlib")

local function legend_fig(opts, polar)
  local fig = plt.figure()
  if polar then
    fig:polar({ 0, 1 }, { 2, 3 }, { label = "line" })
    fig:polar_scatter({ 0, 1 }, { 3, 2 }, { label = "points" })
  else
    fig:plot({ 1, 2 }, { 2, 3 }, { label = "line" })
    fig:scatter({ 1, 2 }, { 3, 2 }, { label = "points" })
  end
  local options = { title = "series", handleedgecolor = "#000000" }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:legend(options)
  return fig
end

test("legend labels and handles accept per-entry arrays", function()
  local fig = legend_fig({
    labelcolors = { "#ff0000", "#0000ff" },
    labelalphas = { 0.4, 0.8 },
    handlealphas = { 0.3, 0.9 },
    handleedgealphas = { 0.5, 0.7 },
    handleedgewidths = { 1, 3 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'fill="#ff0000" fill%-opacity="0.4"[^>]*>line</text>')
  assert_match(svg, 'fill="#0000ff" fill%-opacity="0.8"[^>]*>points</text>')
  assert_match(svg, '<line[^>]*stroke="#1f77b4"[^>]*stroke%-opacity="0.3"')
  assert_match(svg, '<circle[^>]*stroke="#000000" stroke%-width="3" stroke%-opacity="0.7"')
  local style = fig:to_scene().legend_style
  assert_equal(style.labelcolors[2], "#0000ff")
  assert_equal(style.labelalphas[2], 0.8)
  assert_equal(style.handlealphas[1], 0.3)
  assert_equal(style.handleedgealphas[2], 0.7)
  assert_equal(style.handleedgewidths[2], 3)
  assert_error("one entry per label", function()
    legend_fig({ labelcolors = { "#ff0000" } })
  end)
  assert_error("one entry per label", function()
    legend_fig({ labelalphas = { 0.5 } })
  end)
  assert_error("one entry per label", function()
    legend_fig({ handlealphas = { 0.5 } })
  end)
  assert_error("one entry per label", function()
    legend_fig({ handleedgealphas = { 0.5 } })
  end)
  assert_error("one entry per label", function()
    legend_fig({ handleedgewidths = { 1 } })
  end)
  assert_error("must be <= 1", function()
    legend_fig({ labelalphas = { 0.5, 2 } })
  end)
  assert_error("must be >= 0", function()
    legend_fig({ handleedgewidths = { 1, -1 } })
  end)
end)

test("polar legend labels and handles accept per-entry arrays", function()
  local fig = legend_fig({
    labelcolors = { "#ff0000", "#0000ff" },
    labelalphas = { 0.4, 0.8 },
    handlealphas = { 0.3, 0.9 },
    handleedgealphas = { 0.5, 0.7 },
    handleedgewidths = { 1, 3 },
  }, true)
  local svg = fig:to_svg()
  assert_match(svg, 'fill="#ff0000" fill%-opacity="0.4"[^>]*>line</text>')
  assert_match(svg, 'fill="#0000ff" fill%-opacity="0.8"[^>]*>points</text>')
  local style = fig:to_scene().polar.legend
  assert_equal(style.labelcolors[2], "#0000ff")
  assert_equal(style.handlealphas[2], 0.9)
  assert_equal(style.handleedgewidths[2], 3)
end)
