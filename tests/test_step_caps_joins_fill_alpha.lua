local plt = require("luaplotlib")

test("step lines accept line joins and caps", function()
  local fig = plt.figure()
  fig:step({ 1, 2, 3 }, { 2, 4, 3 }, {
    linejoin = "miter", linecap = "square",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="line"[^>]*stroke%-linecap="square" stroke%-linejoin="miter"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.linejoin, "miter")
  assert_equal(style.linecap, "square")
  assert_error("must be miter, round, or bevel", function()
    plt.figure():step({1,2},{1,2},{ linejoin = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():step({1,2},{1,2},{ linecap = "bad" })
  end)
end)

test("step fills accept edge alpha, joins, and caps", function()
  local fig = plt.figure()
  fig:step({ 1, 2, 3 }, { 2, 4, 3 }, {
    fill = true, filledgecolor = "#000000", filledgewidth = 2,
    filledgealpha = 0.5, filllinejoin = "round", filllinecap = "square",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="step%-fill"[^>]*stroke="#000000" stroke%-width="2"[^>]*stroke%-opacity="0.5" stroke%-linejoin="round" stroke%-linecap="square"')
  local scene = fig:to_scene().series[1]
  assert_equal(scene.filledgealpha, 0.5)
  assert_equal(scene.filllinejoin, "round")
  assert_equal(scene.filllinecap, "square")
  assert_error("must be <= 1", function()
    plt.figure():step({1,2},{1,2},{ filledgealpha = 2 })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure():step({1,2},{1,2},{ filllinejoin = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():step({1,2},{1,2},{ filllinecap = "bad" })
  end)
end)
