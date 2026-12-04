local plt = require("luaplotlib")

local function polar_bar(opts)
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_bar({ 0, 1, 2 }, { 2, 3, 4 }, opts or {})
  return fig
end

local function values(fig)
  local tags = {}
  for tag in fig:to_svg():gmatch('<text class="polar%-bar%-value"[^>]*>[^<]*</text>') do
    tags[#tags + 1] = tag
  end
  return tags
end

test("polar_bar accepts per-bar outlines and edge opacity", function()
  local fig = polar_bar({
    linestyles = { "solid", "dashed", "dotted" },
    edgealphas = { 1, 0.8, 0.6 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-bar"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="polar%-bar"[^>]*stroke%-dasharray="2 3"')
  assert_match(svg, 'class="polar%-bar"[^>]*stroke%-opacity="0.8"')
  local style = fig:to_scene().polar.series[1].style
  assert_equal(style.linestyles[2], "dashed")
  assert_equal(style.edgealphas[3], 0.6)
  assert_error("one style per bar", function()
    polar_bar({ linestyles = { "solid" } })
  end)
  assert_error("must be solid", function()
    polar_bar({ linestyles = { "solid", "wavy", "solid" } })
  end)
end)

test("polar_bar accepts per-bar value colors and opacity", function()
  local fig = polar_bar({
    show_values = true,
    valuecolors = { "#ff0000", "#00ff00", "#0000ff" },
    valuealpha = 0.5,
  })
  local tags = values(fig)
  assert_contains(tags[1], 'fill="#ff0000"')
  assert_contains(tags[3], 'fill="#0000ff"')
  assert_contains(tags[1], 'fill-opacity="0.5"')
  local series = fig:to_scene().polar.series[1]
  assert_equal(series.valuecolors[2], "#00ff00")
  assert_equal(series.valuealpha, 0.5)
  assert_error("one color per bar", function()
    polar_bar({ valuecolors = { "#ff0000" } })
  end)
  assert_error("valuealpha must be <= 1", function()
    polar_bar({ valuealpha = 2 })
  end)
end)

test("polar_bar accepts value offsets", function()
  local base = polar_bar({ show_values = true })
  local shifted = polar_bar({ show_values = true, valueoffset = 12 })
  local function coords(fig)
    return values(fig)[1]:match('x="([%d%.%-]+)" y="([%d%.%-]+)"')
  end
  local bx, by = coords(base)
  local sx, sy = coords(shifted)
  assert_true(bx ~= sx or by ~= sy)
  assert_equal(shifted:to_scene().polar.series[1].valueoffset, 12)
  assert_error("valueoffset must be >= 0", function()
    polar_bar({ valueoffset = -1 })
  end)
end)
