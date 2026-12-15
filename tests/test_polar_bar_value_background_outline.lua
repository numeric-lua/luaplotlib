local plt = require("luaplotlib")

local function bar_fig(opts)
  local fig = plt.figure({ width = 480, height = 480 })
  local options = { show_values = true, valuebackgroundcolor = "#ffffff" }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:polar_bar({ 0, 1, 2 }, { 2, 3, 4 }, options)
  return fig
end

test("polar bar value boxes accept outline styles and per-bar arrays", function()
  local fig = bar_fig({
    valuebackgroundedgecolor = "#000000",
    valuebackgroundedgewidth = 2,
    valuebackgroundedgealpha = 0.7,
    valuebackgroundedgecolors = { "#ff0000", "#00ff00", "#0000ff" },
    valuebackgroundedgewidths = { 1, 3, 5 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-bar%-value%-background"[^>]*stroke="#ff0000" stroke%-width="1" stroke%-opacity="0.7"')
  assert_match(svg, 'class="polar%-bar%-value%-background"[^>]*stroke="#0000ff" stroke%-width="5" stroke%-opacity="0.7"')
  local series = fig:to_scene().polar.series[1]
  assert_equal(series.valuebackgroundedgecolor, "#000000")
  assert_equal(series.valuebackgroundedgewidth, 2)
  assert_equal(series.valuebackgroundedgealpha, 0.7)
  assert_equal(series.valuebackgroundedgecolors[2], "#00ff00")
  assert_equal(series.valuebackgroundedgewidths[3], 5)
  assert_error("one entry per bar", function()
    bar_fig({ valuebackgroundedgecolors = { "#ffffff" } })
  end)
  assert_error("one entry per bar", function()
    bar_fig({ valuebackgroundedgewidths = { 1 } })
  end)
  assert_error("must be >= 0", function()
    bar_fig({ valuebackgroundedgewidth = -1 })
  end)
  assert_error("must be <= 1", function()
    bar_fig({ valuebackgroundedgealpha = 2 })
  end)
  assert_error("must be a #RGB", function()
    bar_fig({ valuebackgroundedgecolor = "123" })
  end)
end)
