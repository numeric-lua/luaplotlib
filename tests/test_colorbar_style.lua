local plt = require("luaplotlib")

local function fig_with_bar()
  local fig = plt.figure()
  fig:scatter({ 1, 2, 3 }, { 1, 2, 3 }, {
    c = { 0, 1, 2 }, colorbar = true, colorbar_label = "value",
  })
  return fig
end

test("colorbar_style accepts a width", function()
  local fig = fig_with_bar()
  fig:colorbar_style({ width = 24 })
  assert_contains(fig:to_svg(), 'class="colorbar scatter-colorbar"')
  assert_match(fig:to_svg(), 'data%-width="24"')
  assert_match(fig:to_svg(), 'class="colorbar%-step" x="[^"]*" y="[^"]*" width="24"')
  assert_equal(fig:to_scene().colorbar_style.width, 24)
end)

test("colorbar_style accepts tick typography", function()
  local fig = fig_with_bar()
  fig:colorbar_style({ ticksize = 14, tickcolor = "#ff0000" })
  local svg = fig:to_svg()
  assert_match(svg, 'class="colorbar%-label"[^>]*font%-size="14" fill="#ff0000"')
  assert_match(svg, 'class="colorbar%-tick"[^>]*stroke="#ff0000"')
  local scene = fig:to_scene().colorbar_style
  assert_equal(scene.ticksize, 14)
  assert_equal(scene.tickcolor, "#ff0000")
end)

test("colorbar_style accepts title typography", function()
  local fig = fig_with_bar()
  fig:colorbar_style({ labelsize = 15, labelcolor = "#0000ff" })
  assert_match(fig:to_svg(), 'class="colorbar%-title"[^>]*font%-size="15" fill="#0000ff"')
  local scene = fig:to_scene().colorbar_style
  assert_equal(scene.labelsize, 15)
  assert_equal(scene.labelcolor, "#0000ff")
end)

test("colorbar_style validates options", function()
  local fig = fig_with_bar()
  assert_error("width must be >= 4", function()
    fig:colorbar_style({ width = 2 })
  end)
  assert_error("ticksize must be >= 0.1", function()
    fig:colorbar_style({ ticksize = 0 })
  end)
  assert_error("tickcolor must be a", function()
    fig:colorbar_style({ tickcolor = "123" })
  end)
  assert_error("labelsize must be >= 0.1", function()
    fig:colorbar_style({ labelsize = 0 })
  end)
  assert_error("labelcolor must be a", function()
    fig:colorbar_style({ labelcolor = "123" })
  end)
  assert_error("unsupported colorbar_style option", function()
    fig:colorbar_style({ border = 1 })
  end)
end)

test("colorbar_style applies to polar colorbars", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_heatmap({ { 0, 1 }, { 1, 2 } }, {
    colorbar = true, colorbar_label = "value",
  })
  fig:colorbar_style({
    width = 20, ticksize = 13, tickcolor = "#112233",
    labelsize = 14, labelcolor = "#445566",
  })
  local svg = fig:to_svg()
  assert_contains(svg, 'class="polar-colorbar"')
  assert_match(svg, 'data%-width="20"')
  assert_match(svg, 'class="colorbar%-label"[^>]*font%-size="13" fill="#112233"')
  assert_match(svg, 'class="colorbar%-title"[^>]*font%-size="14" fill="#445566"')
  assert_equal(fig:to_scene().colorbar_style.width, 20)
end)
