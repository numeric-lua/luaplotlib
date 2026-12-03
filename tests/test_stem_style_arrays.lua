local plt = require("luaplotlib")

local function stem_fig(opts)
  local fig = plt.figure()
  fig:stem({ 1, 2, 3 }, { 2, 4, 3 }, opts or {})
  return fig
end

test("stem accepts per-point colors and line styles", function()
  local fig = stem_fig({
    colors = { "#ff0000", "#00ff00", "#0000ff" },
    linestyles = { "solid", "dashed", "dotted" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="stem%-line"[^>]*stroke="#00ff00"')
  assert_contains(svg, 'stroke-dasharray="6 4"')
  assert_contains(svg, 'stroke-dasharray="1.5 3"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.colors[1], "#ff0000")
  assert_equal(style.linestyles[3], "dotted")
  assert_error("match the number of points", function()
    fig:stem({ 1 }, { 1 }, { colors = { "#ff0000", "#00ff00" } })
  end)
  assert_error("must be solid", function()
    fig:stem({ 1 }, { 1 }, { linestyles = { "wavy" } })
  end)
end)

test("stem accepts per-point opacity", function()
  local fig = stem_fig({ alpha = { 0.2, 0.6, 0.9 } })
  local svg = fig:to_svg()
  assert_match(svg, 'class="stem%-line"[^>]*stroke%-opacity="0.2"')
  assert_match(svg, 'class="stem%-marker"[^>]*fill%-opacity="0.9"')
  assert_equal(fig:to_scene().series[1].style.alphas[2], 0.6)
  assert_error("match the number of points", function()
    fig:stem({ 1 }, { 1 }, { alpha = { 0.5, 0.5 } })
  end)
end)

test("stem accepts per-point markers and edge colors", function()
  local fig = stem_fig({
    markers = { "circle", "square", "diamond" },
    markeredgecolors = { "#111111", "#222222", "#333333" },
    markeredgewidth = 1.5,
  })
  local svg = fig:to_svg()
  assert_contains(svg, '<circle class="stem-marker"')
  assert_contains(svg, '<rect class="stem-marker"')
  assert_contains(svg, '<polygon class="stem-marker"')
  assert_match(svg, 'class="stem%-marker"[^>]*stroke="#222222"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.markers[2], "square")
  assert_equal(style.markeredgecolors[3], "#333333")
  assert_error("match the number of points", function()
    fig:stem({ 1 }, { 1 }, { markers = { "circle", "square" } })
  end)
  assert_error("match the number of points", function()
    fig:stem({ 1 }, { 1 }, { markeredgecolors = { "#111111", "#222222" } })
  end)
end)
