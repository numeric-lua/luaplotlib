local plt = require("luaplotlib")

test("bar and barh accept outline joins and caps", function()
  local bar = plt.figure()
  bar:bar({ "a", "b", "c" }, { 2, 4, 3 }, {
    edgecolor = "#000000", linewidth = 2,
    linejoin = "miter", linejoins = { "round", "bevel", "round" },
    linecap = "round", linecaps = { "round", "butt", "square" },
  })
  local svg = bar:to_svg()
  assert_match(svg, 'class="bar"[^>]*stroke%-linejoin="round" stroke%-linecap="round"')
  assert_match(svg, 'class="bar"[^>]*stroke%-linejoin="bevel"')
  assert_match(svg, 'class="bar"[^>]*stroke%-linejoin="round" stroke%-linecap="square"')
  local style = bar:to_scene().series[1].style
  assert_equal(style.linejoin, "miter")
  assert_equal(style.linejoins[2], "bevel")
  assert_equal(style.linecap, "round")
  assert_equal(style.linecaps[3], "square")

  local bh = plt.figure()
  bh:barh({ "a", "b", "c" }, { 2, 4, 3 }, {
    edgecolor = "#000000", linewidth = 2,
    linejoin = "miter", linejoins = { "round", "bevel", "round" },
    linecap = "round", linecaps = { "round", "butt", "square" },
  })
  local bhsvg = bh:to_svg()
  assert_match(bhsvg, 'class="barh"[^>]*stroke%-linejoin="round" stroke%-linecap="round"')
  assert_match(bhsvg, 'class="barh"[^>]*stroke%-linejoin="bevel"')
  assert_match(bhsvg, 'class="barh"[^>]*stroke%-linejoin="round" stroke%-linecap="square"')
  local bhstyle = bh:to_scene().series[1].style
  assert_equal(bhstyle.linejoins[2], "bevel")
  assert_equal(bhstyle.linecaps[3], "square")
  assert_error("must be miter, round, or bevel", function()
    plt.figure():bar({"a"}, {1}, { linejoin = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():barh({"a"}, {1}, { linecap = "bad" })
  end)
  assert_error("must have one value per bar", function()
    plt.figure():bar({"a"}, {1}, { linejoins = { "round", "bevel" } })
  end)
  assert_error("must have one value per bar", function()
    plt.figure():barh({"a"}, {1}, { linecaps = { "round", "butt" } })
  end)
end)

test("polar bars accept outline joins and caps", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_bar({ 0, 1, 2 }, { 2, 4, 3 }, {
    edgecolor = "#000000", linewidth = 2,
    linejoin = "miter", linejoins = { "round", "bevel", "round" },
    linecap = "round", linecaps = { "round", "butt", "square" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-bar"[^>]*stroke%-linejoin="round" stroke%-linecap="round"')
  assert_match(svg, 'class="polar%-bar"[^>]*stroke%-linejoin="bevel"')
  assert_match(svg, 'class="polar%-bar"[^>]*stroke%-linejoin="round" stroke%-linecap="square"')
  local style = fig:to_scene().polar.series[1].style
  assert_equal(style.linejoins[2], "bevel")
  assert_equal(style.linecap, "round")
  assert_equal(style.linecaps[3], "square")
  assert_error("must be miter, round, or bevel", function()
    plt.figure():polar_bar({0},{1},{ linejoins = { "bad" } })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():polar_bar({0},{1},{ linecap = "bad" })
  end)
  assert_error("must have one entry per bar", function()
    plt.figure():polar_bar({0,1},{1,2},{ linecaps = { "round" } })
  end)
end)
