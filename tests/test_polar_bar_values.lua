local plt = require("luaplotlib")

local function polar_bar(opts)
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_bar({ 0, 1, 2 }, { 2, 3, 4 }, opts or {})
  return fig
end

local function labels(fig)
  local out = {}
  for tag in fig:to_svg():gmatch('<text class="polar%-bar%-value"[^>]*>[^<]*</text>') do
    out[#out + 1] = tag
  end
  return out
end

test("polar_bar accepts value labels and typography", function()
  local fig = polar_bar({
    show_values = true, valuecolor = "#ff0000",
    valuesize = 14, valueweight = "bold",
  })
  local tags = labels(fig)
  assert_equal(#tags, 3)
  assert_contains(tags[1], 'font-size="14"')
  assert_contains(tags[1], 'fill="#ff0000"')
  assert_contains(tags[1], 'font-weight="bold"')
  local series = fig:to_scene().polar.series[1]
  assert_equal(series.show_values, true)
  assert_equal(series.valuecolor, "#ff0000")
  assert_equal(series.valuesize, 14)
  assert_equal(series.valueweight, "bold")
  assert_error("must be a boolean", function()
    polar_bar({ show_values = "yes" })
  end)
  assert_error("valuesize must be >= 0.1", function()
    polar_bar({ valuesize = 0 })
  end)
  assert_error("valueweight must be", function()
    polar_bar({ valueweight = "heavy" })
  end)
end)

test("polar_bar values accept string and function formats", function()
  local string_fig = polar_bar({
    show_values = true, valueformat = "%.2f units",
  })
  assert_contains(labels(string_fig)[1], ">2.00 units</text>")

  local function_fig = polar_bar({
    show_values = true,
    valueformat = function(value) return "v=" .. tostring(value) end,
  })
  assert_contains(labels(function_fig)[2], ">v=3</text>")
  assert_error("valueformat must be", function()
    polar_bar({ show_values = true, valueformat = 42 })
  end)
end)
