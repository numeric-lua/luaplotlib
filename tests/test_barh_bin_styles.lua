local plt = require("luaplotlib")

local function barh_fig(opts)
  local fig = plt.figure()
  fig:barh({ "a", "b", "c" }, { 2, 4, 3 }, opts or {})
  return fig
end

local function bars(fig)
  local tags = {}
  for tag in fig:to_svg():gmatch('<rect class="barh"[^>]*/>') do
    tags[#tags + 1] = tag
  end
  return tags
end

test("barh accepts per-bar hatches, styles, and opacity", function()
  local fig = barh_fig({
    hatches = { "/", false, "." },
    linestyles = { "solid", "dashed", "dotted" },
    alphas = { 0.3, 0.6, 0.9 },
    edgealphas = { 1, 0.8, 0.6 },
  })
  local tags = bars(fig)
  assert_contains(tags[1], 'fill="url(#hatch-')
  assert_contains(tags[2], 'fill="#1f77b4"')
  assert_contains(tags[2], 'stroke-dasharray="6 4"')
  assert_contains(tags[3], 'stroke-dasharray="2 3"')
  assert_contains(tags[1], 'fill-opacity="0.3"')
  assert_contains(tags[2], 'stroke-opacity="0.8"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.hatches[1], "/")
  assert_equal(style.hatches[2], false)
  assert_equal(style.linestyles[3], "dotted")
  assert_equal(style.alphas[2], 0.6)
  assert_equal(style.edgealphas[2], 0.8)
  assert_error("one value per bar", function()
    barh_fig({ alphas = { 0.5 } })
  end)
  assert_error("must be solid", function()
    barh_fig({ linestyles = { "solid", "wavy", "solid" } })
  end)
end)

test("barh accepts per-bar value colors", function()
  local fig = barh_fig({
    show_values = true,
    valuecolors = { "#ff0000", "#00ff00", "#0000ff" },
  })
  local colors = {}
  for color in fig:to_svg():gmatch('class="barh%-value"[^>]*fill="([^"]*)"') do
    colors[#colors + 1] = color
  end
  assert_equal(colors[1], "#ff0000")
  assert_equal(colors[2], "#00ff00")
  assert_equal(colors[3], "#0000ff")
  assert_equal(fig:to_scene().series[1].style.valuecolors[2], "#00ff00")
  assert_error("one value per bar", function()
    barh_fig({ valuecolors = { "#ff0000" } })
  end)
  assert_error("must be a", function()
    barh_fig({ valuecolors = { "#ff0000", "123", "#0000ff" } })
  end)
end)
