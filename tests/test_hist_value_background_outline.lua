local plt = require("luaplotlib")

local function hist_fig(opts)
  local fig = plt.figure()
  local options = {
    bins = { 1, 2, 3, 4 }, histtype = "bar", show_values = true,
    valuebackgroundcolor = "#ffffff",
  }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:hist({ 1, 1, 2, 3 }, options)
  return fig
end

test("hist value boxes accept outline styles and per-bin arrays", function()
  local fig = hist_fig({
    valuebackgroundedgecolor = "#000000",
    valuebackgroundedgewidth = 2,
    valuebackgroundedgealpha = 0.7,
    valuebackgroundedgecolors = { "#ff0000", "#00ff00", "#0000ff" },
    valuebackgroundedgewidths = { 1, 3, 5 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="hist%-value%-background"[^>]*stroke="#ff0000" stroke%-width="1" stroke%-opacity="0.7"')
  assert_match(svg, 'class="hist%-value%-background"[^>]*stroke="#0000ff" stroke%-width="5" stroke%-opacity="0.7"')
  local series = fig:to_scene().series[1]
  assert_equal(series.valuebackgroundedgecolor, "#000000")
  assert_equal(series.valuebackgroundedgewidth, 2)
  assert_equal(series.valuebackgroundedgealpha, 0.7)
  assert_equal(series.valuebackgroundedgecolors[2], "#00ff00")
  assert_equal(series.valuebackgroundedgewidths[3], 5)
  assert_error("one entry per bin", function()
    hist_fig({ valuebackgroundedgecolors = { "#ffffff" } })
  end)
  assert_error("one entry per bin", function()
    hist_fig({ valuebackgroundedgewidths = { 1 } })
  end)
  assert_error("must be >= 0", function()
    hist_fig({ valuebackgroundedgewidth = -1 })
  end)
  assert_error("must be <= 1", function()
    hist_fig({ valuebackgroundedgealpha = 2 })
  end)
  assert_error("must be a #RGB", function()
    hist_fig({ valuebackgroundedgecolor = "123" })
  end)
end)
