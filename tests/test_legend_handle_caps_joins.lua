local plt = require("luaplotlib")

test("legend handles accept line caps and per-entry cap arrays", function()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 2, 3 }, { label = "first" })
  fig:plot({ 1, 2 }, { 3, 2 }, { label = "second" })
  fig:legend({
    handlelinecap = "round",
    handlelinecaps = { "square", "butt" },
  })
  local svg = fig:to_svg()
  assert_match(svg, '<line[^>]*stroke%-linecap="square"')
  assert_match(svg, '<line[^>]*stroke%-linecap="butt"')
  local style = fig:to_scene().legend_style
  assert_equal(style.handlelinecap, "round")
  assert_equal(style.handlelinecaps[1], "square")
  assert_error("must be round, butt, or square", function()
    local f = plt.figure(); f:plot({1,2},{2,3},{label="l"})
    f:legend({ handlelinecap = "bad" })
  end)
  assert_error("must have one entry per label", function()
    local f = plt.figure(); f:plot({1,2},{2,3},{label="l"})
    f:legend({ handlelinecaps = { "round", "butt" } })
  end)
  assert_error("must be round, butt, or square", function()
    local f = plt.figure(); f:plot({1,2},{2,3},{label="l"})
    f:legend({ handlelinecaps = { "bad" } })
  end)
end)

test("legend handles accept line joins and outline joins", function()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 2, 3 }, { label = "line" })
  fig:plot({ 1, 2 }, { 3, 2 }, { label = "line2" })
  fig:bar({ "a", "b" }, { 2, 3 }, { label = "bar" })
  fig:legend({
    handlelinejoin = "round",
    handlelinejoins = { "round", "bevel", "round" },
    handleedgejoin = "bevel",
    handleedgecolor = "#000000", handleedgewidth = 1,
  })
  local svg = fig:to_svg()
  assert_match(svg, '<line[^>]*stroke%-linejoin="bevel"')
  assert_match(svg, '<line[^>]*stroke%-linejoin="round"')
  assert_match(svg, 'rx="1"[^>]*stroke%-linejoin="bevel"')
  local style = fig:to_scene().legend_style
  assert_equal(style.handlelinejoin, "round")
  assert_equal(style.handlelinejoins[2], "bevel")
  assert_equal(style.handleedgejoin, "bevel")
  assert_error("must be miter, round, or bevel", function()
    local f = plt.figure(); f:plot({1,2},{2,3},{label="l"})
    f:legend({ handlelinejoin = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    local f = plt.figure(); f:plot({1,2},{2,3},{label="l"})
    f:legend({ handleedgejoin = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    local f = plt.figure(); f:plot({1,2},{2,3},{label="l"})
    f:legend({ handlelinejoins = { "bad" } })
  end)
end)

test("polar legend handles share cap and join options", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar({ 0, 1 }, { 2, 3 }, { label = "line" })
  fig:legend({ handlelinecap = "square", handlelinejoin = "bevel" })
  local svg = fig:to_svg()
  assert_match(svg, '<line[^>]*stroke%-linecap="square"')
  assert_match(svg, '<line[^>]*stroke%-linejoin="bevel"')
  local style = fig:to_scene().polar.legend
  assert_equal(style.handlelinecap, "square")
  assert_equal(style.handlelinejoin, "bevel")
end)
