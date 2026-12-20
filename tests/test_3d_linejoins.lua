local plt = require("luaplotlib")

test("figure3d plot accepts line joins", function()
  local fig = plt.figure3d()
  fig:plot({ 0, 1, 2 }, { 0, 1, 0 }, { 0, 1, 2 }, {
    linestyle = "dashed", linejoin = "round",
  })
  assert_match(fig:to_svg(), 'stroke%-dasharray="6 4"[^>]*stroke%-linejoin="round"')
  assert_equal(fig:to_scene().series[1].linejoin, "round")
  assert_error("must be miter, round, or bevel", function()
    plt.figure3d():plot({0,1},{0,1},{0,1},{ linejoin = "bad" })
  end)
end)

test("figure3d surface accepts scalar wire/column line joins", function()
  local fig = plt.figure3d()
  fig:surface({ 0, 1 }, { 0, 1 }, { { 0, 1 }, { 1, 2 } }, {
    wirelinejoin = "round", collinejoin = "bevel",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'stroke%-linejoin="round"')
  assert_match(svg, 'stroke%-linejoin="bevel"')
  local scene = fig:to_scene().series[1]
  assert_equal(scene.wirelinejoin, "round")
  assert_equal(scene.collinejoin, "bevel")
  assert_error("must be miter, round, or bevel", function()
    plt.figure3d():surface({0,1},{0,1},{{0,1},{1,2}},{ wirelinejoin = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure3d():surface({0,1},{0,1},{{0,1},{1,2}},{ collinejoin = "bad" })
  end)
end)

test("figure3d surface accepts row/column join arrays", function()
  local fig = plt.figure3d()
  fig:surface({ 0, 1, 2 }, { 0, 1 }, {
    { 0, 1, 2 }, { 1, 2, 3 },
  }, {
    wirelinejoins = { "round", "bevel" },
    collinejoins = { "bevel", "round", "bevel" },
  })
  local scene = fig:to_scene().series[1]
  assert_equal(scene.wirelinejoins[2], "bevel")
  assert_equal(scene.collinejoins[3], "bevel")
  assert_error("must have one join per row", function()
    plt.figure3d():surface({0,1},{0,1},{{0,1},{1,2}},
      { wirelinejoins = { "round" } })
  end)
  assert_error("must have one join per column", function()
    plt.figure3d():surface({0,1},{0,1},{{0,1},{1,2}},
      { collinejoins = { "round" } })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure3d():surface({0,1},{0,1},{{0,1},{1,2}},
      { wirelinejoins = { "round", "bad" } })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure3d():surface({0,1},{0,1},{{0,1},{1,2}},
      { collinejoins = { "round", "bad" } })
  end)
end)
