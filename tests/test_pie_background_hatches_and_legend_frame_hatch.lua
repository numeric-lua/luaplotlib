local plt = require("luaplotlib")

test("pie label and percent backgrounds accept hatches", function()
  local pie = plt.figure()
  pie:pie({ 1, 2 }, {
    autopct = "%.0f%%",
    labels = { "a", "b" },
    labelbackgroundcolor = "#fef3c7", labelbackgroundhatch = ".",
    pctbackgroundcolor = "#dbeafe", pctbackgroundhatch = "/",
  })
  local svg = pie:to_svg()
  assert_match(svg, 'class="pie%-label%-background"[^>]*fill="url%(#hatch%-2e%-')
  assert_match(svg, 'class="pie%-percent%-background"[^>]*fill="url%(#hatch%-2f%-')
  local scene = pie:to_scene().pie
  assert_equal(scene.labelbackgroundhatch, ".")
  assert_equal(scene.pctbackgroundhatch, "/")
  assert_error("must be /", function()
    plt.figure():pie({1,2},{ labelbackgroundhatch = "?" })
  end)
  assert_error("must be /", function()
    plt.figure():pie({1,2},{ pctbackgroundhatch = "?" })
  end)

  pie = plt.figure()
  pie:pie({ 1, 2 }, {
    autopct = "%.0f%%",
    labels = { "a", "b" },
    labelbackgroundcolors = { "#fef3c7", "#dcfce7" },
    labelbackgroundhatches = { "|", "o" },
    pctbackgroundcolors = { "#dbeafe", "#fee2e2" },
    pctbackgroundhatches = { "x", "+" },
  })
  svg = pie:to_svg()
  assert_match(svg, 'class="pie%-label%-background"[^>]*fill="url%(#hatch%-7c%-')
  assert_match(svg, 'class="pie%-label%-background"[^>]*fill="url%(#hatch%-6f%-')
  assert_match(svg, 'class="pie%-percent%-background"[^>]*fill="url%(#hatch%-78%-')
  assert_match(svg, 'class="pie%-percent%-background"[^>]*fill="url%(#hatch%-2b%-')
  scene = pie:to_scene().pie
  assert_equal(scene.labelbackgroundhatches[2], "o")
  assert_equal(scene.pctbackgroundhatches[1], "x")
  assert_error("must have one entry per slice", function()
    plt.figure():pie({1,2},{ labelbackgroundhatches = { "." } })
  end)
  assert_error("must have one entry per slice", function()
    plt.figure():pie({1,2},{ pctbackgroundhatches = { "." } })
  end)
end)

test("legend frame accepts framehatch", function()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 1, 2 }, { label = "series" })
  fig:legend({ facecolor = "#fef3c7", framehatch = "." })
  local svg = fig:to_svg()
  assert_match(svg, 'class="legend%-frame"[^>]*fill="url%(#hatch%-2e%-')
  assert_equal(fig:to_scene().legend_style.framehatch, ".")
  assert_error("must be /", function()
    plt.figure():legend({ framehatch = "?" })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar({ 0, 1 }, { 1, 2 }, { label = "curve", linewidth = 1 })
  polar:legend({ facecolor = "#dbeafe", framehatch = "/" })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="legend%-frame"[^>]*fill="url%(#polar%-hatch%-2f%-')
end)
