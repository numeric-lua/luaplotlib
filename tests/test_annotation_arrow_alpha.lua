local plt = require("luaplotlib")

test("annotation arrow accepts opacity", function()
  local fig = plt.figure()
  fig:annotate("a", 2, 2, {
    xytext = { 1, 3 }, arrow = { alpha = 0.35 },
  })
  local svg = fig:to_svg()
  assert_contains(svg, 'stroke-opacity="0.35"')
  assert_contains(svg, 'fill-opacity="0.35"')
  assert_equal(fig:to_scene().annotations[1].arrow.alpha, 0.35)
  assert_error("alpha must be <= 1", function()
    plt.figure():annotate("a", 1, 1, { arrow = { alpha = 2 } })
  end)
end)
