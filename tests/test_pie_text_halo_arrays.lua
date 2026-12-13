local plt = require("luaplotlib")

local function pie_fig(opts)
  local fig = plt.figure()
  local options = { labels = { "one", "two", "three" }, autopct = true }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:pie({ 2, 3, 5 }, options)
  return fig
end

test("pie text halos accept per-slice arrays", function()
  local fig = pie_fig({
    labelhalocolors = { "#f8fafc", "#fef3c7", "#e0f2fe" },
    labelhalowidths = { 1, 2, 3 },
    pcthalocolors = { "#0f172a", "#1e293b", "#334155" },
    pcthalowidths = { 4, 5, 6 },
    haloalphas = { 0.3, 0.6, 0.9 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="pie%-label"[^>]*stroke="#f8fafc" stroke%-width="1" stroke%-opacity="0.3"')
  assert_match(svg, 'class="pie%-label"[^>]*stroke="#e0f2fe" stroke%-width="3" stroke%-opacity="0.9"')
  assert_match(svg, 'class="pie%-percent"[^>]*stroke="#0f172a" stroke%-width="4" stroke%-opacity="0.3"')
  assert_match(svg, 'class="pie%-percent"[^>]*stroke="#334155" stroke%-width="6" stroke%-opacity="0.9"')
  local pie = fig:to_scene().pie
  assert_equal(pie.labelhalocolors[2], "#fef3c7")
  assert_equal(pie.labelhalowidths[3], 3)
  assert_equal(pie.pcthalocolors[1], "#0f172a")
  assert_equal(pie.pcthalowidths[2], 5)
  assert_equal(pie.haloalphas[3], 0.9)
  assert_error("one entry per slice", function()
    pie_fig({ labelhalocolors = { "#ffffff" } })
  end)
  assert_error("one entry per slice", function()
    pie_fig({ labelhalowidths = { 1 } })
  end)
  assert_error("one entry per slice", function()
    pie_fig({ pcthalocolors = { "#ffffff" } })
  end)
  assert_error("one entry per slice", function()
    pie_fig({ pcthalowidths = { 1 } })
  end)
  assert_error("one entry per slice", function()
    pie_fig({ haloalphas = { 0.5 } })
  end)
end)
