local plt = require("luaplotlib")

local function caps_fixture(opts)
  local fig = plt.figure()
  fig:hist({ 1, 2, 2, 3, 4 }, {
    bins = 2, show_values = true,
    valuebackgroundcolor = "#ffffff",
    valuebackgroundedgecolor = "#000000",
    valuebackgroundlinecap = "butt",
    valuebackgroundlinecaps = { "round", "square" },
  })
  local hist = fig:to_scene().series[1]
  assert_equal(hist.valuebackgroundlinecap, "butt")
  assert_equal(hist.valuebackgroundlinecaps[2], "square")
  local hsvg = fig:to_svg()
  assert_match(hsvg, 'class="hist%-value%-background"[^>]*stroke%-linecap="round"')
  assert_match(hsvg, 'class="hist%-value%-background"[^>]*stroke%-linecap="square"')

  local bar = plt.figure()
  bar:bar({ "a", "b" }, { 2, 3 }, {
    show_values = true,
    valuebackgroundcolor = "#ffffff",
    valuebackgroundedgecolor = "#000000",
    valuebackgroundlinecap = "butt",
    valuebackgroundlinecaps = { "round", "square" },
  })
  local bstyle = bar:to_scene().series[1].style
  assert_equal(bstyle.valuebackgroundlinecap, "butt")
  assert_equal(bstyle.valuebackgroundlinecaps[2], "square")
  local bsvg = bar:to_svg()
  assert_match(bsvg, 'class="bar%-value%-background"[^>]*stroke%-linecap="round"')
  assert_match(bsvg, 'class="bar%-value%-background"[^>]*stroke%-linecap="square"')

  local barh = plt.figure()
  barh:barh({ "a", "b" }, { 2, 3 }, {
    show_values = true,
    valuebackgroundcolor = "#ffffff",
    valuebackgroundedgecolor = "#000000",
    valuebackgroundlinecap = "butt",
    valuebackgroundlinecaps = { "round", "square" },
  })
  local bhstyle = barh:to_scene().series[1].style
  assert_equal(bhstyle.valuebackgroundlinecap, "butt")
  assert_equal(bhstyle.valuebackgroundlinecaps[2], "square")
  local bhsvg = barh:to_svg()
  assert_match(bhsvg, 'class="barh%-value%-background"[^>]*stroke%-linecap="round"')
  assert_match(bhsvg, 'class="barh%-value%-background"[^>]*stroke%-linecap="square"')
end

test("bar, barh, and hist value boxes accept outline caps", function()
  caps_fixture()
  assert_error("must be round, butt, or square", function()
    plt.figure():hist({1,2}, { show_values = true, valuebackgroundlinecap = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():bar({"a"}, {1}, { show_values = true, valuebackgroundlinecap = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():barh({"a"}, {1}, { show_values = true, valuebackgroundlinecap = "bad" })
  end)
  assert_error("must have one entry per bin", function()
    plt.figure():hist({1,2}, { bins = 2,
      valuebackgroundlinecaps = { "round" } })
  end)
  assert_error("must have one value per bar", function()
    plt.figure():bar({"a","b"}, {1,2}, { valuebackgroundlinecaps = { "round" } })
  end)
  assert_error("must have one value per bar", function()
    plt.figure():barh({"a","b"}, {1,2}, { valuebackgroundlinecaps = { "round" } })
  end)
end)

test("3D title, axis label, and tick boxes accept outline caps", function()
  local fig = plt.figure3d({ width = 480, height = 360 })
  fig:plot({ 1, 2 }, { 1, 2 }, { 1, 2 })
  fig:title("3D", {
    backgroundcolor = "#ffffff", backgroundedgecolor = "#000000",
    backgroundlinecap = "round",
  })
  fig:axes_label_style({
    backgroundcolor = "#ffffff", backgroundedgecolor = "#000000",
    backgroundlinecap = "square",
  })
  fig:tick_style({
    backgroundcolor = "#ffffff", backgroundedgecolor = "#000000",
    backgroundlinecap = "round",
  })
  fig:xlabel("x"); fig:ylabel("y"); fig:zlabel("z")
  local svg = fig:to_svg()
  assert_match(svg, 'class="title%-background"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="axis%-label%-background"[^>]*stroke%-linecap="square"')
  assert_match(svg, 'class="tick%-label%-background"[^>]*stroke%-linecap="round"')
  local scene = fig:to_scene()
  assert_equal(scene.title_backgroundlinecap, "round")
  assert_equal(scene.label_backgroundlinecap, "square")
  assert_equal(scene.tick_backgroundlinecap, "round")
  assert_error("must be round, butt, or square", function()
    plt.figure3d():title("bad", { backgroundlinecap = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure3d():axes_label_style({ backgroundlinecap = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure3d():tick_style({ backgroundlinecap = "bad" })
  end)
end)
