local plt = require("luaplotlib")

local function pie_fig(opts)
  local fig = plt.figure()
  local options = { shadow = true }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:pie({ 2, 3, 5 }, options)
  return fig
end

test("pie shadows accept per-slice style arrays", function()
  local fig = pie_fig({
    shadow_colors = { "#ff0000", "#00ff00", "#0000ff" },
    shadow_alphas = { 0.2, 0.4, 0.6 },
    shadow_offsets = { { 1, 2 }, { 3, 4 }, { 5, 6 } },
    shadow_edgecolors = { "#111111", "#222222", "#333333" },
    shadow_edgewidths = { 1, 2, 3 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="pie%-shadow"[^>]*fill="#ff0000" fill%-opacity="0.2"')
  assert_match(svg, 'class="pie%-shadow"[^>]*fill="#0000ff" fill%-opacity="0.6"')
  assert_match(svg, 'class="pie%-shadow"[^>]*stroke="#111111" stroke%-width="1"')
  assert_match(svg, 'class="pie%-shadow"[^>]*stroke="#333333" stroke%-width="3"')
  local pie = fig:to_scene().pie
  assert_equal(pie.shadow_colors[1], "#ff0000")
  assert_equal(pie.shadow_alphas[2], 0.4)
  assert_equal(pie.shadow_offsets[3][1], 5)
  assert_equal(pie.shadow_offsets[3][2], 6)
  assert_equal(pie.shadow_edgecolors[2], "#222222")
  assert_equal(pie.shadow_edgewidths[3], 3)
  assert_error("one entry per slice", function()
    pie_fig({ shadow_colors = { "#ffffff" } })
  end)
  assert_error("one entry per slice", function()
    pie_fig({ shadow_offsets = { { 1, 2 } } })
  end)
  assert_error("must be <= 1", function()
    pie_fig({ shadow_alphas = { 0.5, 2, 0.5 } })
  end)
  assert_error("must be a {dx, dy} table", function()
    pie_fig({ shadow_offsets = { { 1, 2 }, { 1 }, { 2, 3 } } })
  end)
  assert_error("must be >= 0", function()
    pie_fig({ shadow_edgewidths = { 1, -1, 1 } })
  end)
end)
