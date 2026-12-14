local plt = require("luaplotlib")

local function barh_fig(opts)
  local fig = plt.figure()
  local options = { show_values = true }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:barh({ 1, 2, 3 }, { 2, 3, 4 }, options)
  return fig
end

test("barh value labels accept halos and per-bar arrays", function()
  local fig = barh_fig({
    valuehalocolor = "#ffffff", valuehalowidth = 2, valuehaloalpha = 0.7,
    valuehalocolors = { "#f8fafc", "#fef3c7", "#e0f2fe" },
    valuehalowidths = { 1, 2, 3 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="barh%-value"[^>]*paint%-order="stroke" stroke="#f8fafc" stroke%-width="1" stroke%-opacity="0.7"')
  assert_match(svg, 'class="barh%-value"[^>]*paint%-order="stroke" stroke="#e0f2fe" stroke%-width="3" stroke%-opacity="0.7"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.valuehalocolor, "#ffffff")
  assert_equal(style.valuehalowidth, 2)
  assert_equal(style.valuehaloalpha, 0.7)
  assert_equal(style.valuehalocolors[2], "#fef3c7")
  assert_equal(style.valuehalowidths[3], 3)
  assert_error("barh valuehalocolors must have one value per bar", function()
    barh_fig({ valuehalocolors = { "#ffffff" } })
  end)
  assert_error("barh valuehalowidths must have one value per bar", function()
    barh_fig({ valuehalowidths = { 1 } })
  end)
  assert_error("valuehalocolor must be a", function()
    barh_fig({ valuehalocolor = "123" })
  end)
  assert_error("must be >= 0", function()
    barh_fig({ valuehalowidth = -1 })
  end)
  assert_error("must be <= 1", function()
    barh_fig({ valuehaloalpha = 2 })
  end)
end)
