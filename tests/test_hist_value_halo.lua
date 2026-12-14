local plt = require("luaplotlib")

local function hist_fig(opts)
  local fig = plt.figure()
  local options = {
    bins = { 1, 2, 3, 4 }, histtype = "bar", show_values = true,
  }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:hist({ 1, 1, 2, 3 }, options)
  return fig
end

test("hist value labels accept halos and per-bin arrays", function()
  local fig = hist_fig({
    valuehalocolor = "#ffffff", valuehalowidth = 2, valuehaloalpha = 0.7,
    valuehalocolors = { "#f8fafc", "#fef3c7", "#e0f2fe" },
    valuehalowidths = { 1, 2, 3 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="hist%-value"[^>]*paint%-order="stroke" stroke="#f8fafc" stroke%-width="1" stroke%-opacity="0.7"')
  assert_match(svg, 'class="hist%-value"[^>]*paint%-order="stroke" stroke="#e0f2fe" stroke%-width="3" stroke%-opacity="0.7"')
  local series = fig:to_scene().series[1]
  assert_equal(series.valuehalocolor, "#ffffff")
  assert_equal(series.valuehalowidth, 2)
  assert_equal(series.valuehaloalpha, 0.7)
  assert_equal(series.valuehalocolors[2], "#fef3c7")
  assert_equal(series.valuehalowidths[3], 3)
  assert_error("one entry per bin", function()
    hist_fig({ valuehalocolors = { "#ffffff" } })
  end)
  assert_error("one entry per bin", function()
    hist_fig({ valuehalowidths = { 1 } })
  end)
  assert_error("valuehalocolor must be a", function()
    hist_fig({ valuehalocolor = "123" })
  end)
  assert_error("must be >= 0", function()
    hist_fig({ valuehalowidth = -1 })
  end)
  assert_error("must be <= 1", function()
    hist_fig({ valuehaloalpha = 2 })
  end)
end)
