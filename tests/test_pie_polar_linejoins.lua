local plt = require("luaplotlib")

test("pie label and percent boxes accept outline line joins", function()
  local fig = plt.figure()
  fig:pie({ 2, 3, 5 }, {
    labels = { "a", "b", "c" }, autopct = true,
    labelbackgroundcolor = "#ffffff",
    labelbackgroundedgecolor = "#000000", labelbackgroundedgewidth = 1,
    labelbackgroundlinejoin = "bevel",
    labelbackgroundlinejoins = { "round", "bevel", "round" },
    pctbackgroundcolor = "#ffffff",
    pctbackgroundedgecolor = "#000000", pctbackgroundedgewidth = 1,
    pctbackgroundlinejoin = "round",
    pctbackgroundlinejoins = { "bevel", "round", "bevel" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="pie%-label%-background"[^>]*stroke%-linejoin="round"')
  assert_match(svg, 'class="pie%-label%-background"[^>]*stroke%-linejoin="bevel"')
  assert_match(svg, 'class="pie%-percent%-background"[^>]*stroke%-linejoin="round"')
  assert_match(svg, 'class="pie%-percent%-background"[^>]*stroke%-linejoin="bevel"')
  local pie = fig:to_scene().pie
  assert_equal(pie.labelbackgroundlinejoin, "bevel")
  assert_equal(pie.labelbackgroundlinejoins[2], "bevel")
  assert_equal(pie.pctbackgroundlinejoin, "round")
  assert_equal(pie.pctbackgroundlinejoins[1], "bevel")
  assert_error("must be miter, round, or bevel", function()
    plt.figure():pie({1,2},{ labelbackgroundlinejoin = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure():pie({1,2},{ pctbackgroundlinejoin = "bad" })
  end)
  assert_error("must have one entry per slice", function()
    plt.figure():pie({1,2},{ labelbackgroundlinejoins = { "round" } })
  end)
  assert_error("must have one entry per slice", function()
    plt.figure():pie({1,2},{ pctbackgroundlinejoins = { "round" } })
  end)
end)

test("polar tick boxes accept per-axis outline line joins", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar({ 0, 1 }, { 2, 3 })
  fig:polar_axes_style({
    tick_backgroundcolor = "#ffffff",
    tick_backgroundedgecolor = "#000000", tick_backgroundedgewidth = 1,
    tick_backgroundlinejoin = "round",
    theta_tick_backgroundlinejoin = "bevel",
    r_tick_backgroundlinejoin = "round",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="theta%-tick%-background"[^>]*stroke%-linejoin="bevel"')
  assert_match(svg, 'class="r%-tick%-background"[^>]*stroke%-linejoin="round"')
  local style = fig:to_scene().polar_axes_style
  assert_equal(style.theta_tick_backgroundlinejoin, "bevel")
  assert_equal(style.r_tick_backgroundlinejoin, "round")
  assert_error("must be miter, round, or bevel", function()
    plt.figure():polar_axes_style({ theta_tick_backgroundlinejoin = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure():polar_axes_style({ r_tick_backgroundlinejoin = "bad" })
  end)
end)
