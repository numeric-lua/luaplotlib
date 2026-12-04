local plt = require("luaplotlib")

local function broken_fig(opts)
  local fig = plt.figure()
  fig:broken_barh({ { 0, 2 }, { 3, 1 }, { 5, 2 } }, { 1, 1 }, opts or {})
  return fig
end

local function rects(fig)
  local tags = {}
  for tag in fig:to_svg():gmatch('<rect class="broken%-barh"[^>]*/>') do
    tags[#tags + 1] = tag
  end
  return tags
end

test("broken_barh accepts per-range colors and hatches", function()
  local fig = broken_fig({
    colors = { "#ff0000", "#00ff00", "#0000ff" },
    hatches = { "/", false, "none" },
  })
  local tags = rects(fig)
  assert_contains(tags[1], 'fill="url(#hatch-')
  assert_contains(tags[1], 'stroke="#ffffff"')
  assert_contains(tags[2], 'fill="#00ff00"')
  assert_contains(tags[3], 'fill="#0000ff"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.colors[1], "#ff0000")
  assert_equal(style.hatches[2], false)
  assert_error("one entry per range", function()
    broken_fig({ colors = { "#ff0000" } })
  end)
  assert_error("must be", function()
    broken_fig({ hatches = { "/", "?", "/" } })
  end)
end)

test("broken_barh accepts per-range outline styles and opacity", function()
  local fig = broken_fig({
    linestyles = { "solid", "dashed", "dotted" },
    alphas = { 0.3, 0.6, 0.9 },
    edgealphas = { 1, 0.8, 0.6 },
  })
  local tags = rects(fig)
  assert_contains(tags[1], 'fill-opacity="0.3"')
  assert_contains(tags[2], 'stroke-opacity="0.8"')
  assert_contains(tags[2], 'stroke-dasharray="6 4"')
  assert_contains(tags[3], 'stroke-dasharray="2 3"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.linestyles[2], "dashed")
  assert_equal(style.alphas[3], 0.9)
  assert_equal(style.edgealphas[2], 0.8)
  assert_error("one entry per range", function()
    broken_fig({ alphas = { 0.5 } })
  end)
  assert_error("must be solid", function()
    broken_fig({ linestyles = { "solid", "wavy", "solid" } })
  end)
end)
