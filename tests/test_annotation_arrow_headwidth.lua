local plt = require("luaplotlib")

test("annotation arrow accepts a head width ratio", function()
  local narrow = plt.figure()
  narrow:annotate("a", 2, 2, {
    xytext = { 1, 3 }, arrow = { head = 10, headwidth = 0.2 },
  })
  local wide = plt.figure()
  wide:annotate("a", 2, 2, {
    xytext = { 1, 3 }, arrow = { head = 10, headwidth = 1.2 },
  })
  local function polygon(fig)
    return fig:to_svg():match('class="annotation%-arrow%-head" points="([^"]*)"')
  end
  assert_true(polygon(narrow) ~= polygon(wide))
  local arrow = narrow:to_scene().annotations[1].arrow
  assert_equal(arrow.headwidth, 0.2)
  assert_error("headwidth must be >= 0", function()
    narrow:annotate("b", 1, 1, { arrow = { headwidth = -1 } })
  end)
end)
