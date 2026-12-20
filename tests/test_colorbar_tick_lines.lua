local plt = require("luaplotlib")

test("colorbar tick lines accept width, caps, and alpha", function()
  local fig = plt.figure()
  fig:imshow({ { 1, 2 }, { 3, 4 } }, {
    colorbar = true, colorbar_tick_values = { 1, 2.5, 4 },
  })
  fig:colorbar_style({
    ticklinewidth = 2.5, tickcapstyle = "round", tickalpha = 0.5,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-tick"[^>]*stroke%-width="2.5"[^>]*stroke%-linecap="round" stroke%-opacity="0.5"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.ticklinewidth, 2.5)
  assert_equal(style.tickcapstyle, "round")
  assert_error("must be round, butt, or square", function()
    plt.figure():colorbar_style({ tickcapstyle = "bad" })
  end)
  assert_error("must be >= 0", function()
    plt.figure():colorbar_style({ ticklinewidth = -1 })
  end)
end)

test("colorbar tick lines accept per-tick widths and caps", function()
  local fig = plt.figure()
  fig:imshow({ { 1, 2 }, { 3, 4 } }, {
    colorbar = true, colorbar_tick_values = { 1, 2.5, 4 },
  })
  fig:colorbar_style({
    ticklinewidths = { 1, 3, 2 },
    tickcapstyles = { "round", "butt", "square" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-tick"[^>]*stroke%-width="3"[^>]*stroke%-linecap="butt"')
  assert_match(svg, 'class="colorbar%-tick"[^>]*stroke%-width="2"[^>]*stroke%-linecap="square"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.ticklinewidths[2], 3)
  assert_equal(style.tickcapstyles[3], "square")
  assert_error("must have one entry per tick", function()
    local f = plt.figure()
    f:imshow({ { 1, 2 }, { 3, 4 } }, {
      colorbar = true, colorbar_tick_values = { 1, 2.5, 4 } })
    f:colorbar_style({ ticklinewidths = { 1 } })
    f:to_svg()
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():colorbar_style({ tickcapstyles = { "round", "bad" } })
  end)
end)

test("polar colorbar tick lines honor style arrays", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_heatmap({ { 1, 2 }, { 3, 4 } }, {
    colorbar = true, colorbar_tick_values = { 1, 2.5, 4 },
  })
  fig:colorbar_style({
    ticklinewidths = { 1.5, 2.5, 3.5 },
    tickcapstyles = { "square", "round", "butt" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-tick"[^>]*stroke%-width="2.5"[^>]*stroke%-linecap="round"')
  local style = fig:to_scene().colorbar_style
  assert_equal(style.ticklinewidths[3], 3.5)
  assert_equal(style.tickcapstyles[1], "square")
end)
