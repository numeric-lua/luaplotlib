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

test("colorbar tick backgrounds accept per-tick arrays", function()
  local fig = colorbar_fig({
    tickbackgroundcolors = { "#fef3c7", "#e0f2fe", "#ede9fe" },
    tickbackgroundalphas = { 0.3, 0.6, 0.9 },
    tickbackgroundpads = { 1, 2, 3 },
    tickbackgroundcorners = { 1, 3, 5 },
    tickbackgroundedgecolors = { "#b45309", "#1d4ed8", "#6d28d9" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-label%-background"[^>]*rx="1" fill="#fef3c7" fill%-opacity="0.3" stroke="#b45309"')
  assert_match(svg, 'class="colorbar%-label%-background"[^>]*rx="5" fill="#ede9fe" fill%-opacity="0.9" stroke="#6d28d9"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.tickbackgroundcolors[2], "#e0f2fe")
  assert_equal(style.tickbackgroundalphas[3], 0.9)
  assert_equal(style.tickbackgroundpads[3], 3)
  assert_equal(style.tickbackgroundcorners[2], 3)
  assert_equal(style.tickbackgroundedgecolors[1], "#b45309")
  assert_error("must have one entry per tick", function()
    local f = colorbar_fig({ tickbackgroundcolors = { "#ffffff" } })
    f:to_svg()
  end)
  assert_error("must have one entry per tick", function()
    local f = colorbar_fig({ tickbackgroundpads = { 1 } })
    f:to_svg()
  end)
  assert_error("must be <= 1", function()
    colorbar_fig({ tickbackgroundalphas = { 0.5, 2, 0.5 } })
  end)
  assert_error("must be >= 0", function()
    colorbar_fig({ tickbackgroundcorners = { 1, -1, 1 } })
  end)
  assert_error("must be a #RGB", function()
    colorbar_fig({ tickbackgroundcolors = { "#ffffff", "123", "#ffffff" } })
  end)
end)

test("polar colorbar tick backgrounds accept per-tick arrays", function()
  local fig = colorbar_fig({
    tickbackgroundcolors = { "#fef3c7", "#e0f2fe", "#ede9fe" },
    tickbackgroundalphas = { 0.3, 0.6, 0.9 },
    tickbackgroundpads = { 1, 2, 3 },
    tickbackgroundcorners = { 1, 3, 5 },
    tickbackgroundedgecolors = { "#b45309", "#1d4ed8", "#6d28d9" },
  }, true)
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-label%-background"[^>]*rx="1" fill="#fef3c7" fill%-opacity="0.3" stroke="#b45309"')
  assert_match(svg, 'class="colorbar%-label%-background"[^>]*rx="5" fill="#ede9fe" fill%-opacity="0.9" stroke="#6d28d9"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.tickbackgroundcolors[2], "#e0f2fe")
  assert_equal(style.tickbackgroundcorners[3], 5)
end)
