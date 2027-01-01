local plt = require("luaplotlib")

test("axis_label_style, annotate, and legend accept background hatches", function()
  local fig = plt.figure()
  fig:xlabel("X", { backgroundcolor = "#f8fafc" })
  fig:ylabel("Y", { backgroundcolor = "#f8fafc" })
  fig:axis_label_style({ backgroundhatch = "." })
  fig:plot({ 1, 2 }, { 1, 2 })
  local svg = fig:to_svg()
  assert_match(svg, 'class="xlabel%-background"[^>]*fill="url%(#hatch%-2e%-')
  assert_match(svg, 'class="ylabel%-background"[^>]*fill="url%(#hatch%-2e%-')
  assert_equal(fig:to_scene().xlabel_backgroundhatch, ".")
  assert_error("must be /", function()
    plt.figure():axis_label_style({ backgroundhatch = "?" })
  end)

  local ann = plt.figure()
  ann:annotate("note", 1, 2, {
    backgroundcolor = "#fef3c7", backgroundhatch = "/",
  })
  ann:plot({ 1, 2 }, { 1, 2 })
  local asvg = ann:to_svg()
  assert_match(asvg, 'class="annotation%-background"[^>]*fill="url%(#hatch%-2f%-')
  assert_equal(ann:to_scene().annotations[1].background.hatch, "/")
  assert_error("must be /", function()
    plt.figure():annotate("bad", 1, 2,
      { backgroundcolor = "#fff", backgroundhatch = "?" })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar({ 0, 1 }, { 1, 2 }, { linewidth = 1 })
  polar:polar_annotate("note", 0, 1, {
    backgroundcolor = "#dbeafe", backgroundhatch = ".",
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="annotation%-background"[^>]*fill="url%(#polar%-hatch%-2e%-')
  assert_error("must be /", function()
    plt.figure():polar_annotate("bad", 0, 1,
      { backgroundcolor = "#fff", backgroundhatch = "?" })
  end)

  local leg = plt.figure()
  leg:plot({ 1, 2 }, { 1, 2 }, { label = "series" })
  leg:legend({
    title = "Legend",
    title_backgroundcolor = "#f8fafc", title_backgroundhatch = "|",
    labelbackgroundcolor = "#fef3c7", labelbackgroundhatch = ".",
  })
  local lsvg = leg:to_svg()
  assert_match(lsvg, 'class="legend%-title%-background"[^>]*fill="url%(#hatch%-7c%-')
  assert_match(lsvg, 'class="legend%-label%-background"[^>]*fill="url%(#hatch%-2e%-')
  assert_error("must be /", function()
    plt.figure():legend({ title_backgroundhatch = "?" })
  end)
  assert_error("must be /", function()
    plt.figure():legend({ labelbackgroundhatch = "?" })
  end)
end)
