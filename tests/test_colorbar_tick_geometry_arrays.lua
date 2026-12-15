local plt = require("luaplotlib")

local function colorbar_fig(opts, polar)
  local fig = plt.figure({ width = 480, height = 480 })
  if polar then
    fig:polar_heatmap({ { 1, 2 }, { 3, 4 } }, {
      colorbar = true, colorbar_tick_values = { 1, 2, 3 },
    })
  else
    fig:scatter({ 1, 2, 3 }, { 2, 3, 4 }, {
      c = { 1, 2, 3 }, colorbar = true,
      colorbar_tick_values = { 1, 2, 3 },
    })
  end
  fig:colorbar_style(opts or {})
  return fig
end

test("colorbar ticks accept per-tick color, alpha, length, rotation, pad", function()
  local fig = colorbar_fig({
    tickcolors = { "#ff0000", "#00ff00", "#0000ff" },
    tickalphas = { 0.4, 0.6, 0.8 },
    ticklengths = { 1, 2, 3 },
    tickrotations = { 0, 10, -15 },
    labelpads = { 2, 4, 6 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-tick"[^>]*stroke="#ff0000"')
  assert_match(svg, 'class="colorbar%-tick"[^>]*stroke="#0000ff"')
  assert_match(svg, 'class="colorbar%-label"[^>]*fill="#ff0000"[^>]*fill%-opacity="0.4"')
  assert_match(svg, 'class="colorbar%-label"[^>]*fill="#0000ff"[^>]*fill%-opacity="0.8"')
  assert_match(svg, 'class="colorbar%-label"[^>]*transform="rotate%(%-15 ')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.tickcolors[2], "#00ff00")
  assert_equal(style.tickalphas[3], 0.8)
  assert_equal(style.ticklengths[2], 2)
  assert_equal(style.tickrotations[3], -15)
  assert_equal(style.labelpads[2], 4)
  assert_error("must have one entry per tick", function()
    local f = colorbar_fig({ tickcolors = { "#ffffff" } })
    f:to_svg()
  end)
  assert_error("must have one entry per tick", function()
    local f = colorbar_fig({ labelpads = { 4 } })
    f:to_svg()
  end)
  assert_error("must be <= 1", function()
    colorbar_fig({ tickalphas = { 0.5, 2, 0.5 } })
  end)
  assert_error("must be >= 0", function()
    colorbar_fig({ ticklengths = { 1, -1, 1 } })
  end)
  assert_error("must be a #RGB", function()
    colorbar_fig({ tickcolors = { "#ffffff", "123", "#ffffff" } })
  end)
end)

test("polar colorbar ticks render per-tick geometry arrays", function()
  local fig = colorbar_fig({
    tickcolors = { "#ff0000", "#00ff00", "#0000ff" },
    tickalphas = { 0.4, 0.6, 0.8 },
    ticklengths = { 1, 2, 3 },
    tickrotations = { 0, 10, -15 },
    labelpads = { 2, 4, 6 },
  }, true)
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-tick"[^>]*stroke="#0000ff"')
  assert_match(svg, 'class="colorbar%-label"[^>]*fill="#0000ff"[^>]*fill%-opacity="0.8"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.ticklengths[3], 3)
  assert_equal(style.tickrotations[2], 10)
  assert_equal(style.labelpads[3], 6)
end)
