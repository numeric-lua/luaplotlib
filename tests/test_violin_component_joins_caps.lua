local plt = require("luaplotlib")

test("violin bodies and summary lines accept joins and caps", function()
  local fig = plt.figure()
  fig:violinplot({ { 1, 2, 3, 4 }, { 2, 3, 4, 5 } }, {
    edgecolor = "#000000",
    bodylinejoin = "miter",
    bodylinejoins = { "round", "bevel" },
    medianlinecap = "square",
    quartilelinecap = "round",
    centerlinecap = "square",
    showmedians = true, showquartiles = true,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="violin%-body"[^>]*stroke%-linejoin="round"')
  assert_match(svg, 'class="violin%-body"[^>]*stroke%-linejoin="bevel"')
  assert_match(svg, 'class="violin%-median"[^>]*stroke%-linecap="square"')
  assert_match(svg, 'class="violin%-quartile"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="violin%-center"[^>]*stroke%-linecap="square"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.bodylinejoin, "round")
  assert_equal(scene.series[2].style.bodylinejoin, "bevel")
  assert_equal(scene.series[1].style.medianlinecap, "square")
  assert_equal(scene.series[1].style.quartilelinecap, "round")
  assert_equal(scene.series[1].style.centerlinecap, "square")
  assert_error("must be miter, round, or bevel", function()
    plt.figure():violinplot({ { 1, 2, 3 } }, { bodylinejoin = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():violinplot({ { 1, 2, 3 } }, { medianlinecap = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():violinplot({ { 1, 2, 3 } }, { quartilelinecap = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():violinplot({ { 1, 2, 3 } }, { centerlinecap = "bad" })
  end)
  assert_error("must have one entry per sample", function()
    plt.figure():violinplot({ { 1, 2, 3 }, { 1, 2, 3 } },
      { bodylinejoins = { "round" } })
  end)
end)
