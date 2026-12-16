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

test("colorbar ticks accept per-tick typography and formatting arrays", function()
  local fig = colorbar_fig({
    tickfontstyles = { "normal", "italic", "italic" },
    tickweights = { "normal", "bold", "bold" },
    ticksizes = { 8, 10, 12 },
    tickformats = { "%.1f", "%.2f", "%.0f" },
    tickbackgroundcolor = "#ffffff",
    tickbackgroundedgecolor = "#000000",
    tickbackgroundedgealpha = 0.65,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-label"[^>]*font%-size="8"[^>]*>1%.0</text>')
  assert_match(svg, 'class="colorbar%-label"[^>]*font%-size="10"[^>]*font%-weight="bold"[^>]*font%-style="italic"[^>]*>2%.00</text>')
  assert_match(svg, 'class="colorbar%-label"[^>]*font%-size="12"[^>]*font%-weight="bold"[^>]*font%-style="italic"[^>]*>3</text>')
  assert_match(svg, 'class="colorbar%-label%-background"[^>]*stroke="#000000" stroke%-width="1" stroke%-opacity="0.65"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.tickfontstyles[2], "italic")
  assert_equal(style.tickweights[2], "bold")
  assert_equal(style.ticksizes[3], 12)
  assert_equal(style.tickformats[3], "%.0f")
  assert_equal(style.tickbackgroundedgealpha, 0.65)
  assert_error("must have one entry per tick", function()
    local f = colorbar_fig({ tickweights = { "bold" } })
    f:to_svg()
  end)
  assert_error("must have one entry per tick", function()
    local f = colorbar_fig({ ticksizes = { 10 } })
    f:to_svg()
  end)
  assert_error("must be normal or italic", function()
    colorbar_fig({ tickfontstyles = { "oblique" } })
  end)
  assert_error("must be normal or bold", function()
    colorbar_fig({ tickweights = { "heavy" } })
  end)
  assert_error("must be a format string or function", function()
    colorbar_fig({ tickformats = { 10 } })
  end)
  assert_error("must be <= 1", function()
    colorbar_fig({ tickbackgroundedgealpha = 2 })
  end)
end)

test("polar colorbar ticks accept per-tick typography arrays", function()
  local fig = colorbar_fig({
    tickfontstyles = { "normal", "italic", "italic" },
    tickweights = { "normal", "bold", "bold" },
    ticksizes = { 8, 10, 12 },
    tickformats = { "%.1f", "%.2f", "%.0f" },
  }, true)
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-label"[^>]*font%-size="12"[^>]*font%-weight="bold"[^>]*font%-style="italic"[^>]*>3</text>')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.tickformats[2], "%.2f")
  assert_equal(style.ticksizes[2], 10)
end)
