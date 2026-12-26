local plt = require("luaplotlib")

test("pie accepts plural leader color/width/style/cap/alpha arrays", function()
  local fig = plt.figure()
  fig:pie({ 1, 2, 3 }, {
    labels = { "a", "b", "c" },
    leader_colors = { "#ff0000", "#00ff00", "#0000ff" },
    leader_widths = { 1, 2, 3 },
    leader_linestyles = { "dashed", "dotted", "solid" },
    leader_capstyles = { "round", "square", "butt" },
    leader_alphas = { 0.3, 0.5, 0.7 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="pie%-label%-line"[^>]*stroke="#ff0000" stroke%-width="1" stroke%-dasharray="6 4" stroke%-opacity="0.3" stroke%-linecap="round"')
  assert_match(svg, 'class="pie%-label%-line"[^>]*stroke="#00ff00" stroke%-width="2" stroke%-dasharray="2 3" stroke%-opacity="0.5" stroke%-linecap="square"')
  assert_match(svg, 'class="pie%-label%-line"[^>]*stroke="#0000ff" stroke%-width="3" stroke%-opacity="0.7"')
  local pie = fig:to_scene().pie
  assert_equal(pie.leader_colors[2], "#00ff00")
  assert_equal(pie.leader_widths[3], 3)
  assert_equal(pie.leader_styles[1], "dashed")
  assert_equal(pie.leader_capstyles[2], "square")
  assert_equal(pie.leader_alphas[3], 0.7)
  assert_error("must have one entry per slice", function()
    plt.figure():pie({1,2},{ leader_colors = { "#fff" } })
  end)
  assert_error("must have one entry per slice", function()
    plt.figure():pie({1,2},{ leader_widths = { 1 } })
  end)
  assert_error("must have one entry per slice", function()
    plt.figure():pie({1,2},{ leader_linestyles = { "solid" } })
  end)
  assert_error("must have one entry per slice", function()
    plt.figure():pie({1,2},{ leader_capstyles = { "round" } })
  end)
  assert_error("must have one entry per slice", function()
    plt.figure():pie({1,2},{ leader_alphas = { 0.5 } })
  end)
end)
