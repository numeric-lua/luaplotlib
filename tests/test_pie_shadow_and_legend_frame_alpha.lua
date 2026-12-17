local plt = require("luaplotlib")

local function pie_fig(opts)
  local fig = plt.figure()
  local options = { shadow = true }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:pie({ 2, 3, 5 }, options)
  return fig
end

test("pie shadows accept scalar and per-slice edge opacity styles", function()
  local fig = pie_fig({
    shadow_edgecolor = "#000000", shadow_edgewidth = 1,
    shadow_edgealpha = 0.7,
    shadow_edgecolors = { "#ff0000", "#00ff00", "#0000ff" },
    shadow_edgewidths = { 1, 2, 3 },
    shadow_edgealphas = { 0.4, 0.6, 0.8 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="pie%-shadow"[^>]*stroke="#ff0000" stroke%-width="1" stroke%-opacity="0.4"')
  assert_match(svg, 'class="pie%-shadow"[^>]*stroke="#0000ff" stroke%-width="3" stroke%-opacity="0.8"')
  local pie = fig:to_scene().pie
  assert_equal(pie.shadow_edgecolor, "#000000")
  assert_equal(pie.shadow_edgewidth, 1)
  assert_equal(pie.shadow_edgealpha, 0.7)
  assert_equal(pie.shadow_edgecolors[2], "#00ff00")
  assert_equal(pie.shadow_edgewidths[3], 3)
  assert_equal(pie.shadow_edgealphas[2], 0.6)
  assert_error("must be a #RGB", function()
    pie_fig({ shadow_edgecolor = "123" })
  end)
  assert_error("must be >= 0", function()
    pie_fig({ shadow_edgewidth = -1 })
  end)
  assert_error("must be <= 1", function()
    pie_fig({ shadow_edgealpha = 2 })
  end)
  assert_error("one entry per slice", function()
    pie_fig({ shadow_edgealphas = { 0.5 } })
  end)
end)

test("legend frame outline accepts independent opacity", function()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 2, 3 }, { label = "line" })
  fig:legend({
    facecolor = "#ffffff", edgecolor = "#000000",
    framealpha = 0.8, frameedgealpha = 0.5, framelinewidth = 2,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="legend%-frame"[^>]*fill%-opacity="0.8" stroke="#000000" stroke%-width="2" stroke%-opacity="0.5"')
  local style = fig:to_scene().legend_style
  assert_equal(style.framealpha, 0.8)
  assert_equal(style.frameedgealpha, 0.5)
  assert_error("must be <= 1", function()
    local f = plt.figure(); f:plot({1,2},{2,3},{label="l"})
    f:legend({ frameedgealpha = 2 })
  end)
end)

test("polar legend frame outline accepts independent opacity", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar({ 0, 1 }, { 2, 3 }, { label = "line" })
  fig:legend({
    facecolor = "#ffffff", edgecolor = "#000000",
    framealpha = 0.8, frameedgealpha = 0.5, framelinewidth = 2,
  })
  assert_match(fig:to_svg(), 'class="legend%-frame"[^>]*fill%-opacity="0.8" stroke="#000000" stroke%-width="2" stroke%-opacity="0.5"')
  assert_equal(fig:to_scene().polar.legend.frameedgealpha, 0.5)
end)
