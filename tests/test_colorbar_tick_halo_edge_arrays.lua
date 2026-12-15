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

test("colorbar tick backgrounds and halos accept per-tick arrays", function()
  local fig = colorbar_fig({
    tickbackgroundcolor = "#ffffff",
    tickbackgroundedgecolor = "#000000",
    tickbackgroundedgewidths = { 1, 2, 3 },
    tickbackgroundedgealphas = { 0.4, 0.6, 0.9 },
    tickhalocolor = "#ffffff",
    tickhalocolors = { "#ff0000", "#00ff00", "#0000ff" },
    tickhalowidths = { 1, 2, 3 },
    tickhaloalphas = { 0.3, 0.5, 0.8 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-label%-background"[^>]*stroke="#000000" stroke%-width="1" stroke%-opacity="0.4"')
  assert_match(svg, 'class="colorbar%-label%-background"[^>]*stroke="#000000" stroke%-width="3" stroke%-opacity="0.9"')
  assert_match(svg, 'class="colorbar%-label"[^>]*stroke="#ff0000" stroke%-width="1" stroke%-opacity="0.3"')
  assert_match(svg, 'class="colorbar%-label"[^>]*stroke="#0000ff" stroke%-width="3" stroke%-opacity="0.8"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.tickbackgroundedgewidths[2], 2)
  assert_equal(style.tickbackgroundedgealphas[3], 0.9)
  assert_equal(style.tickhalocolors[2], "#00ff00")
  assert_equal(style.tickhalowidths[3], 3)
  assert_equal(style.tickhaloalphas[2], 0.5)
  assert_error("must have one entry per tick", function()
    local f = colorbar_fig({ tickhalocolors = { "#ffffff" } })
    f:to_svg()
  end)
  assert_error("must have one entry per tick", function()
    local f = colorbar_fig({ tickhalowidths = { 1 } })
    f:to_svg()
  end)
  assert_error("must be <= 1", function()
    colorbar_fig({ tickhaloalphas = { 0.5, 2, 0.5 } })
  end)
  assert_error("must be >= 0", function()
    colorbar_fig({ tickbackgroundedgewidths = { 1, -1, 1 } })
  end)
  assert_error("must be a #RGB", function()
    colorbar_fig({ tickhalocolors = { "#ffffff", "123", "#ffffff" } })
  end)
end)

test("polar colorbar tick halo and edge arrays render", function()
  local fig = colorbar_fig({
    tickbackgroundcolor = "#ffffff",
    tickbackgroundedgecolor = "#000000",
    tickbackgroundedgewidths = { 1, 2, 3 },
    tickbackgroundedgealphas = { 0.4, 0.6, 0.9 },
    tickhalocolors = { "#ff0000", "#00ff00", "#0000ff" },
    tickhalowidths = { 1, 2, 3 },
    tickhaloalphas = { 0.3, 0.5, 0.8 },
  }, true)
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-label%-background"[^>]*stroke%-width="3" stroke%-opacity="0.9"')
  assert_match(svg, 'class="colorbar%-label"[^>]*stroke="#0000ff" stroke%-width="3" stroke%-opacity="0.8"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.tickbackgroundedgewidths[2], 2)
  assert_equal(style.tickhalocolors[3], "#0000ff")
  assert_equal(style.tickhaloalphas[3], 0.8)
end)
