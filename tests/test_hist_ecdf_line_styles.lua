local plt = require("luaplotlib")

test("hist bars accept per-bin joins, caps, and line alpha", function()
  local fig = plt.figure()
  fig:hist({ 0.5, 1.5, 2.5, 4.0 }, {
    bins = { 0, 1, 2, 3, 5 }, edgecolor = "#000000", linewidth = 2,
    edgealpha = 0.9,
    linejoin = "miter",
    linejoins = { "round", "bevel", "round", "bevel" },
    linecap = "round",
    linecaps = { "round", "butt", "square", "round" },
    linealpha = 0.4,
    linealphas = { 0.2, 0.5, 0.8, 0.9 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="hist%-bin"[^>]*stroke%-opacity="0.2" stroke%-linejoin="round" stroke%-linecap="round"')
  assert_match(svg, 'class="hist%-bin"[^>]*stroke%-opacity="0.5" stroke%-linejoin="bevel"')
  assert_match(svg, 'class="hist%-bin"[^>]*stroke%-opacity="0.8" stroke%-linejoin="round" stroke%-linecap="square"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.linejoins[2], "bevel")
  assert_equal(style.linecaps[3], "square")
  assert_equal(style.linealpha, 0.4)
  assert_equal(style.linealphas[2], 0.5)
  assert_error("must be miter, round, or bevel", function()
    plt.figure():hist({1,2},{ linejoin = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():hist({1,2},{ linecap = "bad" })
  end)
  assert_error("must be <= 1", function()
    plt.figure():hist({1,2},{ linealpha = 2 })
  end)
  assert_error("must have one entry per bin", function()
    plt.figure():hist({1,2},{ bins = 2, linejoins = { "round" } })
  end)
  assert_error("arrays require histtype bar", function()
    plt.figure():hist({1,2},{ bins = 2, histtype = "step",
      linecaps = { "round", "square" } })
  end)
end)

test("ecdf lines accept line caps and joins", function()
  local fig = plt.figure()
  fig:ecdf({ 1, 2, 3, 4 }, { linecap = "square", linejoin = "bevel" })
  local svg = fig:to_svg()
  assert_match(svg, 'class="line"[^>]*stroke%-linecap="square" stroke%-linejoin="bevel"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.linecap, "square")
  assert_equal(style.linejoin, "bevel")
  assert_error("must be round, butt, or square", function()
    plt.figure():ecdf({1,2},{ linecap = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure():ecdf({1,2},{ linejoin = "bad" })
  end)
end)
