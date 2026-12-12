local plt = require("luaplotlib")

local function pie_fig(opts)
  local fig = plt.figure()
  local options = { labels = { "one", "two" }, autopct = true }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:pie({ 2, 3 }, options)
  return fig
end

test("pie labels and percentages accept text halos", function()
  local fig = pie_fig({
    labelhalocolor = "#f8fafc", labelhalowidth = 3,
    pcthalocolor = "#0f172a", pcthalowidth = 4, haloalpha = 0.8,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="pie%-label"[^>]*paint%-order="stroke" stroke="#f8fafc" stroke%-width="3" stroke%-opacity="0.8"')
  assert_match(svg, 'class="pie%-percent"[^>]*paint%-order="stroke" stroke="#0f172a" stroke%-width="4" stroke%-opacity="0.8"')
  local pie = fig:to_scene().pie
  assert_equal(pie.labelhalocolor, "#f8fafc")
  assert_equal(pie.labelhalowidth, 3)
  assert_equal(pie.pcthalocolor, "#0f172a")
  assert_equal(pie.pcthalowidth, 4)
  assert_equal(pie.haloalpha, 0.8)
  assert_error("labelhalocolor must be a", function()
    pie_fig({ labelhalocolor = "123" })
  end)
  assert_error("pcthalocolor must be a", function()
    pie_fig({ pcthalocolor = "123" })
  end)
  assert_error("must be >= 0", function()
    pie_fig({ labelhalowidth = -1 })
  end)
  assert_error("must be >= 0", function()
    pie_fig({ pcthalowidth = -1 })
  end)
  assert_error("must be <= 1", function()
    pie_fig({ haloalpha = 2 })
  end)
end)

test("zero-width pie halos are omitted", function()
  local fig = pie_fig({ labelhalocolor = "#ffffff", labelhalowidth = 0 })
  assert_not_contains(fig:to_svg(), 'class="pie-label" paint-order="stroke"')
end)
