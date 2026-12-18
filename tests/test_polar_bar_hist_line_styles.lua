local plt = require("luaplotlib")

test("polar bar accepts scalar linestyle fallback and linejoin", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_bar({ 0, 1, 2 }, { 3, 4, 5 }, {
    width = 0.5, linestyle = "dashed", linejoin = "round",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-bar"[^>]*stroke%-dasharray="6 4" stroke%-linejoin="round"')
  local style = fig:to_scene().polar.series[1].style
  assert_equal(style.linestyle, "dashed")
  assert_equal(style.linejoin, "round")
  assert_error("must be solid, dashed, or dotted", function()
    local f = plt.figure(); f:polar_bar({0},{1},{ linestyle = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    local f = plt.figure(); f:polar_bar({0},{1},{ linejoin = "bad" })
  end)
end)

test("histogram accepts scalar linestyle, linejoin, and linecap", function()
  local fig = plt.figure()
  fig:hist({ 1, 2, 2, 3, 4 }, {
    bins = 3, linestyle = "dashed", linejoin = "round",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="hist%-bin"[^>]*stroke%-dasharray="6 4" stroke%-linejoin="round"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.linestyle, "dashed")
  assert_equal(style.linejoin, "round")

  local step = plt.figure()
  step:hist({ 1, 2, 3, 4 }, {
    bins = 3, histtype = "step", linestyle = "dotted", linecap = "square",
  })
  local step_svg = step:to_svg()
  assert_match(step_svg, 'class="hist%-step"[^>]*stroke%-dasharray="2 3" stroke%-linecap="square"')
  assert_equal(step:to_scene().series[1].style.linecap, "square")
  assert_error("must be solid, dashed, or dotted", function()
    local f = plt.figure(); f:hist({1,2,3},{ linestyle = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    local f = plt.figure(); f:hist({1,2,3},{ linejoin = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    local f = plt.figure(); f:hist({1,2,3},{ linecap = "bad" })
  end)
end)
