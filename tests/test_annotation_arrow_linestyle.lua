local plt = require("luaplotlib")

test("annotation arrow accepts line styles", function()
  for style, dash in pairs({ dashed = "6 4", dotted = "2 3" }) do
    local fig = plt.figure()
    fig:annotate("a", 2, 2, {
      xytext = { 1, 3 }, arrow = { linestyle = style },
    })
    assert_contains(fig:to_svg(), 'stroke-dasharray="' .. dash .. '"')
    assert_equal(fig:to_scene().annotations[1].arrow.linestyle, style)
  end
  assert_error("linestyle must be solid", function()
    plt.figure():annotate("a", 1, 1, { arrow = { linestyle = "wavy" } })
  end)
end)
