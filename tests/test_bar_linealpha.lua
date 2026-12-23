local plt = require("luaplotlib")

test("bar and barh accept independent line alpha", function()
  local bar = plt.figure()
  bar:bar({ "a", "b", "c" }, { 2, 4, 3 }, {
    edgecolor = "#000000", edgealpha = 0.8,
    linealpha = 0.4,
    linealphas = { 0.2, 0.5, 0.8 },
  })
  local svg = bar:to_svg()
  assert_match(svg, 'class="bar"[^>]*stroke%-opacity="0.2"')
  assert_match(svg, 'class="bar"[^>]*stroke%-opacity="0.5"')
  local style = bar:to_scene().series[1].style
  assert_equal(style.linealpha, 0.4)
  assert_equal(style.linealphas[2], 0.5)

  local bh = plt.figure()
  bh:barh({ "a", "b", "c" }, { 2, 4, 3 }, {
    edgecolor = "#000000", edgealpha = 0.8,
    linealpha = 0.4,
    linealphas = { 0.2, 0.5, 0.8 },
  })
  local bhsvg = bh:to_svg()
  assert_match(bhsvg, 'class="barh"[^>]*stroke%-opacity="0.2"')
  assert_match(bhsvg, 'class="barh"[^>]*stroke%-opacity="0.5"')
  local bhstyle = bh:to_scene().series[1].style
  assert_equal(bhstyle.linealpha, 0.4)
  assert_equal(bhstyle.linealphas[2], 0.5)
  assert_error("must be <= 1", function()
    plt.figure():bar({"a"}, {1}, { linealpha = 2 })
  end)
  assert_error("must have one value per bar", function()
    plt.figure():bar({"a"}, {1}, { linealphas = { 0.5, 0.6 } })
  end)
  assert_error("must have one value per bar", function()
    plt.figure():barh({"a"}, {1}, { linealphas = { 0.5, 0.6 } })
  end)
end)

test("polar bars accept independent line alpha", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_bar({ 0, 1, 2 }, { 2, 4, 3 }, {
    edgecolor = "#000000", edgealpha = 0.8,
    linealpha = 0.4,
    linealphas = { 0.2, 0.5, 0.8 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-bar"[^>]*stroke%-opacity="0.2"')
  assert_match(svg, 'class="polar%-bar"[^>]*stroke%-opacity="0.5"')
  local style = fig:to_scene().polar.series[1].style
  assert_equal(style.linealpha, 0.4)
  assert_equal(style.linealphas[2], 0.5)
  assert_error("must be <= 1", function()
    plt.figure():polar_bar({0},{1},{ linealpha = 2 })
  end)
  assert_error("must have one entry per bar", function()
    plt.figure():polar_bar({0,1},{1,2},{ linealphas = { 0.5 } })
  end)
end)
