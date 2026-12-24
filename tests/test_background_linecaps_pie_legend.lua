local plt = require("luaplotlib")

test("pie label and percent boxes accept outline caps", function()
  local fig = plt.figure()
  fig:pie({ 10, 20, 30 }, {
    labels = { "a", "b", "c" }, autopct = "%.0f%%",
    edgecolor = "#000000",
    labelbackgroundcolor = "#ffffff",
    labelbackgroundedgecolor = "#000000", labelbackgroundlinecap = "butt",
    labelbackgroundlinecaps = { "round", "square", "round" },
    pctbackgroundcolor = "#ffffff",
    pctbackgroundedgecolor = "#000000", pctbackgroundlinecap = "butt",
    pctbackgroundlinecaps = { "square", "round", "square" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="pie%-label%-background"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="pie%-label%-background"[^>]*stroke%-linecap="square"')
  assert_match(svg, 'class="pie%-percent%-background"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="pie%-percent%-background"[^>]*stroke%-linecap="square"')
  local pie = fig:to_scene().pie
  assert_equal(pie.labelbackgroundlinecap, "butt")
  assert_equal(pie.labelbackgroundlinecaps[2], "square")
  assert_equal(pie.pctbackgroundlinecap, "butt")
  assert_equal(pie.pctbackgroundlinecaps[3], "square")
  assert_error("must be round, butt, or square", function()
    plt.figure():pie({1,2}, { labelbackgroundlinecap = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():pie({1,2}, { pctbackgroundlinecap = "bad" })
  end)
  assert_error("must have one entry per slice", function()
    plt.figure():pie({1,2}, { labelbackgroundlinecaps = { "round" } })
  end)
end)

test("legend label and title boxes accept outline caps", function()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 2, 3 }, { label = "one", color = "#1f77b4" })
  fig:plot({ 1, 2 }, { 3, 4 }, { label = "two", color = "#d62728" })
  fig:legend({
    title = "series",
    title_backgroundcolor = "#ffffff",
    title_backgroundedgecolor = "#000000",
    title_backgroundlinecap = "round",
    labelbackgroundcolor = "#ffffff",
    labelbackgroundedgecolor = "#000000",
    labelbackgroundlinecap = "butt",
    labelbackgroundlinecaps = { "square", "round" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="legend%-title%-background"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="legend%-label%-background"[^>]*stroke%-linecap="square"')
  assert_match(svg, 'class="legend%-label%-background"[^>]*stroke%-linecap="round"')
  local style = fig:to_scene().legend_style
  assert_equal(style.title_backgroundlinecap, "round")
  assert_equal(style.labelbackgroundlinecap, "butt")
  assert_equal(style.labelbackgroundlinecaps[1], "square")
  assert_error("must be round, butt, or square", function()
    plt.figure():legend({ title_backgroundlinecap = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():legend({ labelbackgroundlinecap = "bad" })
  end)
end)

test("polar bar value boxes accept outline caps", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_bar({ 0, 1 }, { 2, 3 }, {
    show_values = true, color = "#1f77b4",
    valuebackgroundcolor = "#ffffff",
    valuebackgroundedgecolor = "#000000",
    valuebackgroundlinecap = "butt",
    valuebackgroundlinecaps = { "round", "square" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-bar%-value%-background"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="polar%-bar%-value%-background"[^>]*stroke%-linecap="square"')
  local series = fig:to_scene().polar.series[1]
  assert_equal(series.valuebackgroundlinecap, "butt")
  assert_equal(series.valuebackgroundlinecaps[2], "square")
  assert_error("must be round, butt, or square", function()
    plt.figure():polar_bar({0},{1},{ valuebackgroundlinecap = "bad" })
  end)
  assert_error("must have one entry per bar", function()
    plt.figure():polar_bar({0,1},{1,2},{ valuebackgroundlinecaps = { "round" } })
  end)
end)
