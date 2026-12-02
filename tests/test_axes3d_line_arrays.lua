local plt = require("luaplotlib")

local function fig3d(opts)
  local fig = plt.figure3d()
  fig:plot({ 0, 1, 2 }, { 0, 1, 2 }, { 0, 1, 2 }, opts or {})
  return fig
end

local function line_tags(fig)
  local tags = {}
  for tag in fig:to_svg():gmatch('<line x1="[^"]*" y1="[^"]*" x2="[^"]*" y2="[^"]*"[^>]*/>') do
    tags[#tags + 1] = tag
  end
  return tags
end

test("3-D plot accepts per-point colors and widths", function()
  local fig = fig3d({
    colors = { "#ff0000", "#00ff00", "#0000ff" },
    linewidths = { 1, 3, 5 },
  })
  local svg = fig:to_svg()
  assert_contains(svg, 'stroke="#00ff00" stroke-width="3"')
  assert_contains(svg, 'stroke="#0000ff" stroke-width="5"')
  local scene = fig:to_scene().series[1]
  assert_equal(scene.colors[1], "#ff0000")
  assert_equal(scene.linewidths[3], 5)
  assert_error("one entry per point", function()
    fig:plot({ 1 }, { 1 }, { 1 }, { colors = { "#ff0000", "#00ff00" } })
  end)
  assert_error("non%-negative", function()
    fig:plot({ 1 }, { 1 }, { 1 }, { linewidths = { -1 } })
  end)
end)

test("3-D plot accepts per-point line styles", function()
  local fig = fig3d({
    linestyles = { "solid", "dashed", "dotted" },
  })
  local svg = fig:to_svg()
  assert_contains(svg, 'stroke-dasharray="6 4"')
  assert_contains(svg, 'stroke-dasharray="1.5 3"')
  assert_equal(fig:to_scene().series[1].linestyles[2], "dashed")
  assert_error("must be solid", function()
    fig:plot({ 1 }, { 1 }, { 1 }, { linestyles = { "wavy" } })
  end)
end)

test("3-D plot accepts per-point opacity", function()
  local fig = fig3d({ alpha = { 0.2, 0.5, 0.8 } })
  local svg = fig:to_svg()
  assert_contains(svg, 'stroke-opacity="0.5"')
  assert_contains(svg, 'stroke-opacity="0.8"')
  assert_equal(fig:to_scene().series[1].alphas[1], 0.2)
  assert_error("in %[0, 1%]", function()
    fig:plot({ 1 }, { 1 }, { 1 }, { alpha = 2 })
  end)
end)

test("3-D plot accepts per-point markers", function()
  local fig = fig3d({
    markers = { "circle", "square", "diamond" }, markersize = 5,
  })
  local svg = fig:to_svg()
  assert_contains(svg, '<circle class="line3d-marker"')
  assert_contains(svg, '<rect class="line3d-marker"')
  assert_contains(svg, '<polygon class="line3d-marker"')
  assert_equal(fig:to_scene().series[1].markers[3], "diamond")
  assert_error("one entry per point", function()
    fig:plot({ 1 }, { 1 }, { 1 }, { markers = { "circle", "square" } })
  end)
  assert_error("must be circle", function()
    fig:plot({ 1 }, { 1 }, { 1 }, { markers = { "star" } })
  end)
end)
