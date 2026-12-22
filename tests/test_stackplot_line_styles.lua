local plt = require("luaplotlib")

test("stackplot layers accept line joins, caps, and alpha", function()
  local fig = plt.figure()
  fig:stackplot({ 1, 2, 3 }, {
    { 1, 2, 1 }, { 2, 1, 2 }, { 1, 2, 3 },
  }, {
    edgecolor = "#000000", linewidth = 2, edgealpha = 0.9,
    linejoin = "miter",
    linejoins = { "round", "bevel", "round" },
    linecap = "round",
    linecaps = { "round", "butt", "square" },
    linealpha = 0.5,
    linealphas = { 0.2, 0.5, 0.8 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="fill%-between" data%-stack="true"[^>]*stroke%-opacity="0.2" stroke%-linejoin="round" stroke%-linecap="round"')
  assert_match(svg, 'class="fill%-between" data%-stack="true"[^>]*stroke%-opacity="0.5" stroke%-linejoin="bevel"')
  assert_match(svg, 'class="fill%-between" data%-stack="true"[^>]*stroke%-opacity="0.8" stroke%-linejoin="round" stroke%-linecap="square"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.linejoin, "round")
  assert_equal(scene.series[2].style.linecap, "butt")
  assert_equal(scene.series[1].linealpha, 0.2)
  assert_equal(scene.series[3].linealpha, 0.8)
  assert_error("must be miter, round, or bevel", function()
    plt.figure():stackplot({1,2},{{1,2}},{ linejoin = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():stackplot({1,2},{{1,2}},{ linecap = "bad" })
  end)
  assert_error("must match the number of series", function()
    plt.figure():stackplot({1,2},{{1,2},{2,1}},{ linejoins = { "round" } })
  end)
  assert_error("must match the number of series", function()
    plt.figure():stackplot({1,2},{{1,2},{2,1}},{ linealphas = { 0.5 } })
  end)
  assert_error("must be <= 1", function()
    plt.figure():stackplot({1,2},{{1,2}},{ linealpha = 2 })
  end)
end)
