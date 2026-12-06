local plt = require("luaplotlib")

local function fig3d()
  local fig = plt.figure3d()
  fig:plot({ 1, 2 }, { 1, 2 }, { 1, 2 })
  return fig
end

test("3-D axis labels accept weight and opacity", function()
  local fig = fig3d()
  fig:axes_label_style({ fontweight = "bold", alpha = 0.6 })
  local svg = fig:to_svg()
  for _, class in ipairs({ "xlabel", "ylabel", "zlabel" }) do
    assert_match(svg, 'class="' .. class ..
      '"[^>]*font%-weight="bold" fill%-opacity="0.6"')
  end
  local scene = fig:to_scene()
  assert_equal(scene.label_fontweight, "bold")
  assert_equal(scene.label_alpha, 0.6)
  assert_error("fontweight must be normal or bold", function()
    fig:axes_label_style({ fontweight = "heavy" })
  end)
  assert_error("alpha must be <= 1", function()
    fig:axes_label_style({ alpha = 2 })
  end)
end)

test("3-D ticks accept bold weight", function()
  local fig = fig3d()
  fig:tick_style({ fontweight = "bold" })
  assert_match(fig:to_svg(),
    'class="axes3d%-ticks"[^>]*font%-weight="bold"')
  assert_equal(fig:to_scene().tick_fontweight, "bold")
  assert_error("fontweight must be normal or bold", function()
    fig:tick_style({ fontweight = "heavy" })
  end)
end)

test("3-D box accepts line style and opacity", function()
  local fig = fig3d()
  fig:box_style({ linestyle = "dashed", alpha = 0.5 })
  local svg = fig:to_svg()
  assert_match(svg,
    'class="axes3d%-box%-line"[^>]*stroke%-dasharray="6 4" stroke%-opacity="0.5"')
  local scene = fig:to_scene()
  assert_equal(scene.box_linestyle, "dashed")
  assert_equal(scene.box_alpha, 0.5)
  fig:box_style({ linestyle = "dotted" })
  assert_match(fig:to_svg(),
    'class="axes3d%-box%-line"[^>]*stroke%-dasharray="2 3"')
  assert_error("must be solid", function()
    fig:box_style({ linestyle = "wavy" })
  end)
  assert_error("alpha must be <= 1", function()
    fig:box_style({ alpha = 2 })
  end)
end)
