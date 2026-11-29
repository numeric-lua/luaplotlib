local plt = require("luaplotlib")

test("annotation arrow accepts line caps", function()
  local fig = plt.figure()
  fig:annotate("a", 2, 2, {
    xytext = { 1, 3 }, arrow = { capstyle = "square" },
  })
  assert_contains(fig:to_svg(), 'stroke-linecap="square"')
  assert_equal(fig:to_scene().annotations[1].arrow.capstyle, "square")
  assert_error("capstyle must be round", function()
    plt.figure():annotate("a", 1, 1, { arrow = { capstyle = "flat" } })
  end)
end)
