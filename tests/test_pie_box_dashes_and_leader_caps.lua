local plt = require("luaplotlib")

test("pie label and percent boxes accept dashed outlines", function()
  local fig = plt.figure()
  fig:pie({ 2, 3, 5 }, {
    labels = { "a", "b", "c" }, autopct = true,
    labelbackgroundcolor = "#ffffff",
    labelbackgroundedgecolor = "#000000", labelbackgroundedgewidth = 1,
    labelbackgroundlinestyle = "dotted",
    labelbackgroundlinestyles = { "solid", "dashed", "dotted" },
    pctbackgroundcolor = "#ffffff",
    pctbackgroundedgecolor = "#000000", pctbackgroundedgewidth = 1,
    pctbackgroundlinestyle = "dashed",
    pctbackgroundlinestyles = { "dashed", "dotted", "dashed" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="pie%-label%-background"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="pie%-label%-background"[^>]*stroke%-dasharray="2 3"')
  assert_match(svg, 'class="pie%-percent%-background"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="pie%-percent%-background"[^>]*stroke%-dasharray="2 3"')
  local pie = fig:to_scene().pie
  assert_equal(pie.labelbackgroundlinestyle, "dotted")
  assert_equal(pie.labelbackgroundlinestyles[2], "dashed")
  assert_equal(pie.pctbackgroundlinestyle, "dashed")
  assert_equal(pie.pctbackgroundlinestyles[2], "dotted")
  assert_error("must be solid, dashed, or dotted", function()
    plt.figure():pie({1,2},{ labelbackgroundlinestyle = "bad" })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    plt.figure():pie({1,2},{ pctbackgroundlinestyle = "bad" })
  end)
  assert_error("must have one entry per slice", function()
    plt.figure():pie({1,2},{ labelbackgroundlinestyles = { "dashed" } })
  end)
  assert_error("must have one entry per slice", function()
    plt.figure():pie({1,2},{ pctbackgroundlinestyles = { "dashed" } })
  end)
end)

test("pie leaders accept scalar and per-slice cap styles", function()
  local fig = plt.figure()
  fig:pie({ 2, 3, 5 }, {
    labels = { "a", "b", "c" },
    leader_capstyle = "round",
  })
  assert_match(fig:to_svg(), 'class="pie%-label%-line"[^>]*stroke%-linecap="round"')
  assert_equal(fig:to_scene().pie.leader_capstyle, "round")

  local per_slice = plt.figure()
  per_slice:pie({ 2, 3, 5 }, {
    labels = { "a", "b", "c" },
    leader_capstyle = { "round", "butt", "square" },
  })
  local svg = per_slice:to_svg()
  assert_match(svg, 'class="pie%-label%-line"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="pie%-label%-line"[^>]*stroke%-linecap="square"')
  local pie = per_slice:to_scene().pie
  assert_equal(pie.leader_capstyle, "round")
  assert_equal(pie.leader_capstyles[3], "square")
  assert_error("must be round, butt, or square", function()
    plt.figure():pie({1,2},{ leader_capstyle = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():pie({1,2},{ leader_capstyle = { "round", "bad" } })
  end)
  assert_error("must have one entry per slice", function()
    plt.figure():pie({1,2},{ leader_capstyle = { "round" } })
  end)
end)
