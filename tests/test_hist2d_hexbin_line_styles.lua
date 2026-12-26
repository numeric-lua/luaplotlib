local plt = require("luaplotlib")

test("hist2d and hexbin cells accept line caps, alpha, and dash", function()
  local fig = plt.figure()
  fig:hist2d({ 1, 2, 3, 4 }, { 1, 2, 3, 4 }, {
    bins = 2, edgecolor = "#000000", linewidth = 1,
    edgealpha = 0.8, linealpha = 0.4,
    linecap = "square", linestyle = "dashed",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="hist2d%-cell"[^>]*stroke%-opacity="0.4" stroke%-linecap="square" stroke%-dasharray="6 4"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.linealpha, 0.4)
  assert_equal(style.linecap, "square")
  assert_equal(style.linestyle, "dashed")
  assert_error("must be <= 1", function()
    plt.figure():hist2d({1},{1},{ linealpha = 2 })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():hist2d({1},{1},{ linecap = "bad" })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    plt.figure():hist2d({1},{1},{ linestyle = "bad" })
  end)

  local hex = plt.figure()
  hex:hexbin({ 1, 2, 3, 4 }, { 1, 2, 3, 4 }, {
    gridsize = 2, mincnt = 1, edgecolor = "#000000", linewidth = 1,
    edgealpha = 0.8, linealpha = 0.3,
    linecap = "round", linestyle = "dotted",
  })
  local hsvg = hex:to_svg()
  assert_match(hsvg, 'class="hexbin%-cell"[^>]*stroke%-opacity="0.3" stroke%-linecap="round" stroke%-dasharray="2 3"')
  local hstyle = hex:to_scene().series[1].style
  assert_equal(hstyle.linealpha, 0.3)
  assert_equal(hstyle.linecap, "round")
  assert_equal(hstyle.linestyle, "dotted")
  assert_error("must be <= 1", function()
    plt.figure():hexbin({1},{1},{ linealpha = 2 })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():hexbin({1},{1},{ linecap = "bad" })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    plt.figure():hexbin({1},{1},{ linestyle = "bad" })
  end)
end)
