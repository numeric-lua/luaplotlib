local plt = require("luaplotlib")

test("annotation arrows and colorbars accept hatch options", function()
  local ann = plt.figure()
  ann:annotate("note", 1, 2, {
    xytext = { 0.2, 0.4 },
    arrow = { color = "#d62728", headcolor = "#fca5a5", headhatch = "/" },
  })
  ann:plot({ 1, 2 }, { 1, 2 })
  local asvg = ann:to_svg()
  assert_match(asvg, 'class="annotation%-arrow%-head"[^>]*fill="url%(#hatch%-2f%-')
  assert_equal(ann:to_scene().annotations[1].arrow.headhatch, "/")
  assert_error("must be /", function()
    plt.figure():annotate("bad", 1, 2, { arrow = { headhatch = "?" } })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar({ 0, 1 }, { 1, 2 }, { linewidth = 1 })
  polar:polar_annotate("note", 0, 1, {
    xytext = { 1.0, 2.0 },
    arrow = { color = "#d62728", headcolor = "#fca5a5", headhatch = "." },
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="annotation%-arrow%-head"[^>]*fill="url%(#polar%-hatch%-2e%-')
  assert_error("must be /", function()
    plt.figure():polar_annotate("bad", 0, 1, { arrow = { headhatch = "?" } })
  end)

  local cbfig = plt.figure()
  cbfig:imshow({ { 1, 2 }, { 3, 4 } }, {
    colorbar = true, colorbar_label = "value",
  })
  cbfig:colorbar_style({
    titlebackgroundcolor = "#f8fafc", titlebackgroundhatch = "|",
    tickbackgroundcolor = "#fef3c7", tickbackgroundhatch = ".",
  })
  local csvg = cbfig:to_svg()
  assert_match(csvg, 'class="colorbar%-title%-background"[^>]*fill="url%(#hatch%-7c%-')
  assert_match(csvg, 'class="colorbar%-label%-background"[^>]*fill="url%(#hatch%-2e%-')
  local cstyle = cbfig:to_scene().colorbar_style
  assert_equal(cstyle.titlebackgroundhatch, "|")
  assert_equal(cstyle.tickbackgroundhatch, ".")
  assert_error("must be /", function()
    plt.figure():colorbar_style({ titlebackgroundhatch = "?" })
  end)
  assert_error("must be /", function()
    plt.figure():colorbar_style({ tickbackgroundhatch = "?" })
  end)

  cbfig = plt.figure()
  cbfig:imshow({ { 1, 2 }, { 3, 4 } }, {
    colorbar = true, colorbar_label = "value",
    colorbar_tick_values = { 1, 2, 3, 4 },
  })
  cbfig:colorbar_style({
    tickbackgroundcolors = { "#fee2e2", "#fef3c7", "#dcfce7", "#dbeafe" },
    tickbackgroundhatches = { "o", "x", "/", "|" },
  })
  csvg = cbfig:to_svg()
  assert_match(csvg, 'class="colorbar%-label%-background"[^>]*fill="url%(#hatch%-6f%-')
  assert_match(csvg, 'class="colorbar%-label%-background"[^>]*fill="url%(#hatch%-78%-')
  assert_equal(cbfig:to_scene().colorbar_style.tickbackgroundhatches[2], "x")
  assert_error("must be /", function()
    plt.figure():colorbar_style({ tickbackgroundhatches = { "?", "x" } })
  end)
end)
