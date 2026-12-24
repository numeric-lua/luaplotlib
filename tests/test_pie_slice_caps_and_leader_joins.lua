local plt = require("luaplotlib")

test("pie slices and shadows accept outline caps", function()
  local fig = plt.figure()
  fig:pie({ 20, 30, 50 }, {
    edgecolor = "#000000",
    linecap = "butt", linecaps = { "round", "square", "round" },
    shadow = true, shadow_edgecolor = "#111111", shadow_edgewidth = 1,
    shadow_linecap = "butt",
    shadow_linecaps = { "square", "round", "square" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="pie%-slice"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="pie%-slice"[^>]*stroke%-linecap="square"')
  assert_match(svg, 'class="pie%-shadow"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="pie%-shadow"[^>]*stroke%-linecap="square"')
  local pie = fig:to_scene().pie
  assert_equal(pie.linecap, "butt")
  assert_equal(pie.linecaps[2], "square")
  assert_equal(pie.shadow_linecap, "butt")
  assert_equal(pie.shadow_linecaps[1], "square")
  assert_error("must be round, butt, or square", function()
    plt.figure():pie({1,2}, { linecap = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():pie({1,2}, { shadow_linecap = "bad" })
  end)
  assert_error("must have one entry per slice", function()
    plt.figure():pie({1,2}, { linecaps = { "round" } })
  end)
  assert_error("must have one entry per slice", function()
    plt.figure():pie({1,2}, { shadow_linecaps = { "round" } })
  end)
end)

test("pie leader lines accept line joins", function()
  local fig = plt.figure()
  fig:pie({ 20, 30, 50 }, {
    leader_visible = true,
    leader_linejoin = "miter",
    leader_linejoins = { "round", "bevel", "round" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="pie%-label%-line"[^>]*stroke%-linejoin="round"')
  assert_match(svg, 'class="pie%-label%-line"[^>]*stroke%-linejoin="bevel"')
  local pie = fig:to_scene().pie
  assert_equal(pie.leader_linejoin, "miter")
  assert_equal(pie.leader_linejoins[2], "bevel")
  assert_error("must be miter, round, or bevel", function()
    plt.figure():pie({1,2}, { leader_linejoin = "bad" })
  end)
  assert_error("must have one entry per slice", function()
    plt.figure():pie({1,2}, { leader_linejoins = { "round" } })
  end)
end)
