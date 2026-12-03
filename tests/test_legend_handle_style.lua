local plt = require("luaplotlib")

local function bar_legend(opts)
  local fig = plt.figure()
  fig:bar({ 1, 2 }, { 3, 4 }, { label = "bars" })
  fig:legend(opts or {})
  return fig
end

test("legend handles accept height", function()
  local fig = bar_legend({ handleheight = 16 })
  assert_match(fig:to_svg(), 'class="legend".-<rect x="[^"]*" y="[^"]*" width="20" height="16"')
  local style = fig:to_scene().legend_style
  assert_equal(style.handleheight, 16)
  assert_error("handleheight must be >= 0.1", function()
    fig:legend({ handleheight = 0 })
  end)
end)

test("legend handles accept line width", function()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 1, 2 }, { label = "line" })
  fig:legend({ handlelinewidth = 5 })
  assert_match(fig:to_svg(), 'class="legend".-stroke="#1f77b4" stroke%-width="5"')
  assert_equal(fig:to_scene().legend_style.handlelinewidth, 5)
  assert_error("handlelinewidth must be >= 0", function()
    fig:legend({ handlelinewidth = -1 })
  end)
end)

test("legend handles accept marker size", function()
  local fig = plt.figure()
  fig:scatter({ 1, 2 }, { 1, 2 }, { label = "points" })
  fig:legend({ handlemarkersize = 7 })
  assert_match(fig:to_svg(), 'class="legend".-<circle cx="[^"]*" cy="[^"]*" r="7"')
  assert_equal(fig:to_scene().legend_style.handlemarkersize, 7)
  assert_error("handlemarkersize must be >= 0.1", function()
    fig:legend({ handlemarkersize = 0 })
  end)
end)

test("legend handles accept opacity and edge color", function()
  local fig = plt.figure()
  fig:scatter({ 1, 2 }, { 1, 2 }, { label = "points" })
  fig:legend({ handlealpha = 0.5, handleedgecolor = "#123456" })
  assert_match(fig:to_svg(), 'class="legend".-<circle cx="[^"]*" cy="[^"]*" r="4" fill="#1f77b4" fill%-opacity="0.5" stroke="#123456"')
  local style = fig:to_scene().legend_style
  assert_equal(style.handlealpha, 0.5)
  assert_equal(style.handleedgecolor, "#123456")
  assert_error("handlealpha must be <= 1", function()
    fig:legend({ handlealpha = 2 })
  end)
  assert_error("handleedgecolor must be a", function()
    fig:legend({ handleedgecolor = "123" })
  end)
end)

test("legend handle styling applies to polar legends", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar({ 0, 1 }, { 1, 2 }, { label = "polar" })
  fig:legend({
    handleheight = 14, handlelinewidth = 4,
    handlealpha = 0.6, handleedgecolor = "#654321",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-legend".-stroke="#1f77b4" stroke%-width="4".-stroke%-opacity="0.6"')
  local style = fig:to_scene().polar.legend
  assert_equal(style.handleheight, 14)
  assert_equal(style.handlelinewidth, 4)
  assert_equal(style.handleedgecolor, "#654321")
end)
