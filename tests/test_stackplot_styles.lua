local plt = require("luaplotlib")

local function stack_fig(opts)
  local fig = plt.figure()
  fig:stackplot({ 1, 2, 3 }, {
    { 1, 2, 1 }, { 2, 1, 2 },
  }, opts or {})
  return fig
end

local function polygons(fig)
  local tags = {}
  for tag in fig:to_svg():gmatch('<polygon class="fill%-between"[^>]*/>') do
    tags[#tags + 1] = tag
  end
  return tags
end

test("stackplot accepts per-series opacity and edge colors", function()
  local fig = stack_fig({
    alphas = { 0.3, 0.7 },
    edgecolors = { "#ff0000", "#00ff00" },
  })
  local tags = polygons(fig)
  assert_contains(tags[1], 'fill-opacity="0.3"')
  assert_contains(tags[1], 'stroke="#ff0000"')
  assert_contains(tags[2], 'fill-opacity="0.7"')
  assert_contains(tags[2], 'stroke="#00ff00"')
  local scenes = fig:to_scene().series
  assert_equal(scenes[1].style.alpha, 0.3)
  assert_equal(scenes[2].style.edgecolor, "#00ff00")
  assert_error("match the number of series", function()
    stack_fig({ alphas = { 0.5 } })
  end)
  assert_error("must be a", function()
    stack_fig({ edgecolors = { "#ff0000", "123" } })
  end)
end)

test("stackplot accepts per-series outline widths and styles", function()
  local fig = stack_fig({
    linewidths = { 1, 3 },
    linestyles = { "solid", "dashed" },
  })
  local tags = polygons(fig)
  assert_contains(tags[1], 'stroke-width="1"')
  assert_contains(tags[2], 'stroke-width="3"')
  assert_contains(tags[2], 'stroke-dasharray="6 4"')
  local scenes = fig:to_scene().series
  assert_equal(scenes[2].style.linewidth, 3)
  assert_equal(scenes[2].style.linestyle, "dashed")
  assert_error("must be >= 0", function()
    stack_fig({ linewidths = { -1, 1 } })
  end)
  assert_error("must be solid", function()
    stack_fig({ linestyles = { "wavy", "solid" } })
  end)
end)

test("stackplot accepts per-series hatches", function()
  local fig = stack_fig({ hatches = { "/", false } })
  local tags = polygons(fig)
  assert_contains(tags[1], 'fill="url(#hatch-')
  assert_contains(tags[2], 'fill="#ff7f0e"')
  local scenes = fig:to_scene().series
  assert_equal(scenes[1].style.hatch, "/")
  assert_equal(scenes[2].style.hatch, false)
  assert_error("match the number of series", function()
    stack_fig({ hatches = { "/" } })
  end)
  assert_error("must be", function()
    stack_fig({ hatches = { "/", "?" } })
  end)
end)
