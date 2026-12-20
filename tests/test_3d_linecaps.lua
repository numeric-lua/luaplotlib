local plt = require("luaplotlib")

test("figure3d plot accepts line caps", function()
  local fig = plt.figure3d()
  fig:plot({ 0, 1, 2 }, { 0, 1, 0 }, { 0, 1, 2 }, {
    linestyle = "dashed", linecap = "round",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'stroke%-dasharray="6 4"[^>]*stroke%-linecap="round"')
  assert_equal(fig:to_scene().series[1].linecap, "round")
  assert_error("must be round, butt, or square", function()
    plt.figure3d():plot({0,1},{0,1},{0,1},{ linecap = "bad" })
  end)
end)

test("figure3d surface accepts scalar wire/column line caps", function()
  local fig = plt.figure3d()
  fig:surface({ 0, 1 }, { 0, 1 }, { { 0, 1 }, { 1, 2 } }, {
    wirelinecap = "round", collinecap = "square",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'stroke%-linecap="round"')
  assert_match(svg, 'stroke%-linecap="square"')
  local scene = fig:to_scene().series[1]
  assert_equal(scene.wirelinecap, "round")
  assert_equal(scene.collinecap, "square")
  assert_error("must be round, butt, or square", function()
    plt.figure3d():surface({0,1},{0,1},{{0,1},{1,2}},{ wirelinecap = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure3d():surface({0,1},{0,1},{{0,1},{1,2}},{ collinecap = "bad" })
  end)
end)

test("figure3d surface accepts row/column cap arrays", function()
  local fig = plt.figure3d()
  fig:surface({ 0, 1, 2 }, { 0, 1 }, {
    { 0, 1, 2 }, { 1, 2, 3 },
  }, {
    wirelinecaps = { "round", "square" },
    collinecaps = { "butt", "round", "square" },
  })
  local scene = fig:to_scene().series[1]
  assert_equal(scene.wirelinecaps[2], "square")
  assert_equal(scene.collinecaps[3], "square")
  assert_error("must have one cap per row", function()
    plt.figure3d():surface({0,1},{0,1},{{0,1},{1,2}},
      { wirelinecaps = { "round" } })
  end)
  assert_error("must have one cap per column", function()
    plt.figure3d():surface({0,1},{0,1},{{0,1},{1,2}},
      { collinecaps = { "round" } })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure3d():surface({0,1},{0,1},{{0,1},{1,2}},
      { wirelinecaps = { "round", "bad" } })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure3d():surface({0,1},{0,1},{{0,1},{1,2}},
      { collinecaps = { "round", "bad" } })
  end)
end)
