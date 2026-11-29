local plt = require("luaplotlib")

test("annotation arrow accepts a target gap", function()
  local fig = plt.figure()
  fig:annotate("a", 2, 2, {
    xytext = { 1, 3 }, arrow = { shrink = 6 },
  })
  local x2, y2 = fig:to_svg():gmatch('class="annotation%-arrow" x1="[^"]*" y1="[^"]*" x2="([%d%.%-]+)" y2="([%d%.%-]+)"')()
  local head_x = fig:to_svg():match('class="annotation%-arrow%-head" points="([%d%.%-]+),')
  assert_true(head_x ~= nil)
  assert_true(math.abs(tonumber(head_x) - tonumber(x2)) < 0.001)
  assert_equal(fig:to_scene().annotations[1].arrow.shrink, 6)
  assert_error("shrink must be >= 0", function()
    plt.figure():annotate("a", 1, 1, { arrow = { shrink = -1 } })
  end)
end)

test("polar annotation arrows accept the new options", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_annotate("a", 0, 3, {
    xytext = { 1, 5 }, arrow = {
      headwidth = 0.9, linestyle = "dotted", alpha = 0.5,
      capstyle = "butt", shrink = 3,
    },
  })
  local svg = fig:to_svg()
  assert_contains(svg, 'stroke-linecap="butt"')
  assert_contains(svg, 'stroke-opacity="0.5"')
  local arrow = fig:to_scene().annotations[1].arrow
  assert_equal(arrow.headwidth, 0.9)
  assert_equal(arrow.shrink, 3)
end)
