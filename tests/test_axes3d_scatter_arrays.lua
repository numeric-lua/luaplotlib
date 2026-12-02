local plt = require("luaplotlib")

local function fig3d(opts)
  local fig = plt.figure3d()
  fig:scatter({ 0, 1, 2 }, { 0, 1, 2 }, { 0, 1, 2 }, opts or {})
  return fig
end

local function marker_tags(fig)
  local tags = {}
  for tag in fig:to_svg():gmatch('<[^>]*class="scatter3d%-marker"[^>]*/>') do
    tags[#tags + 1] = tag
  end
  return tags
end

test("3-D scatter accepts per-point colors", function()
  local fig = fig3d({ colors = { "#ff0000", "#00ff00", "#0000ff" } })
  local tags = marker_tags(fig)
  assert_contains(tags[1], 'fill="#ff0000"')
  assert_contains(tags[3], 'fill="#0000ff"')
  assert_equal(fig:to_scene().series[1].colors[2], "#00ff00")
  assert_error("one entry per point", function()
    fig:scatter({ 1 }, { 1 }, { 1 }, { colors = { "#ff0000", "#00ff00" } })
  end)
end)

test("3-D scatter accepts per-point sizes", function()
  local fig = fig3d({ sizes = { 2, 5, 8 } })
  local tags = marker_tags(fig)
  assert_contains(tags[1], 'r="2"')
  assert_contains(tags[3], 'r="8"')
  assert_equal(fig:to_scene().series[1].markersizes[2], 5)
  assert_error("positive", function()
    fig:scatter({ 1 }, { 1 }, { 1 }, { sizes = { 0 } })
  end)
end)

test("3-D scatter accepts per-point markers", function()
  local fig = fig3d({ markers = { "circle", "square", "diamond" } })
  local svg = fig:to_svg()
  assert_contains(svg, '<rect class="scatter3d-marker"')
  assert_contains(svg, '<polygon class="scatter3d-marker"')
  assert_equal(fig:to_scene().series[1].markers[3], "diamond")
  assert_error("must be circle", function()
    fig:scatter({ 1 }, { 1 }, { 1 }, { markers = { "star" } })
  end)
end)

test("3-D scatter accepts per-point opacity", function()
  local fig = fig3d({ alpha = { 0.3, 0.6, 0.9 } })
  local tags = marker_tags(fig)
  assert_contains(tags[1], 'fill-opacity="0.3"')
  assert_contains(tags[3], 'fill-opacity="0.9"')
  assert_equal(fig:to_scene().series[1].alphas[2], 0.6)
  assert_error("in %[0, 1%]", function()
    fig:scatter({ 1 }, { 1 }, { 1 }, { alpha = 2 })
  end)
end)

test("3-D scatter accepts per-point edge colors", function()
  local fig = fig3d({
    edgecolors = { "#111111", "#222222", "#333333" }, edgewidth = 2,
  })
  local tags = marker_tags(fig)
  assert_contains(tags[1], 'stroke="#111111" stroke-width="2"')
  assert_contains(tags[3], 'stroke="#333333" stroke-width="2"')
  assert_equal(fig:to_scene().series[1].edgecolors[2], "#222222")
  assert_error("one entry per point", function()
    fig:scatter({ 1 }, { 1 }, { 1 },
      { edgecolors = { "#111111", "#222222" } })
  end)
end)
