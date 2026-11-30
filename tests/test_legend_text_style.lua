local plt = require("luaplotlib")

local function fig_with_legend()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 1, 2 }, { label = "line" })
  fig:legend({ title = "series" })
  return fig
end

test("legend accepts label color and opacity", function()
  local fig = fig_with_legend()
  fig:legend({ labelcolor = "#ff0000", labelalpha = 0.6 })
  local svg = fig:to_svg()
  assert_match(svg, '<text x="[^"]*" y="[^"]*" font%-size="11" fill="#ff0000" fill%-opacity="0.6">line</text>')
  local style = fig:to_scene().legend_style
  assert_equal(style.labelcolor, "#ff0000")
  assert_equal(style.labelalpha, 0.6)
  assert_error("labelcolor must be a", function()
    fig:legend({ labelcolor = "123" })
  end)
  assert_error("labelalpha must be <= 1", function()
    fig:legend({ labelalpha = 2 })
  end)
end)

test("legend accepts title color and opacity", function()
  local fig = fig_with_legend()
  fig:legend({ titlecolor = "#00ff00", titlealpha = 0.7 })
  local svg = fig:to_svg()
  assert_match(svg, 'class="legend%-title"[^>]*fill="#00ff00" fill%-opacity="0.7"')
  local style = fig:to_scene().legend_style
  assert_equal(style.titlecolor, "#00ff00")
  assert_equal(style.titlealpha, 0.7)
  assert_error("titlecolor must be a", function()
    fig:legend({ titlecolor = "123" })
  end)
  assert_error("titlealpha must be <= 1", function()
    fig:legend({ titlealpha = 2 })
  end)
end)

test("legend accepts a frame line width", function()
  local fig = fig_with_legend()
  fig:legend({ framelinewidth = 3 })
  assert_match(fig:to_svg(), 'class="legend%-frame"[^>]*stroke%-width="3"')
  assert_equal(fig:to_scene().legend_style.framelinewidth, 3)
  assert_error("framelinewidth must be >= 0", function()
    fig:legend({ framelinewidth = -1 })
  end)
end)

test("legend text styling works in polar legends", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar({ 0, 1 }, { 1, 2 }, { label = "polar line" })
  fig:legend({
    title = "polar", labelcolor = "#123456", labelalpha = 0.8,
    titlecolor = "#654321", titlealpha = 0.5, framelinewidth = 2,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="legend%-frame"[^>]*stroke%-width="2"')
  assert_match(svg, 'class="legend%-title"[^>]*fill="#654321" fill%-opacity="0.5"')
  local style = fig:to_scene().polar.legend
  assert_equal(style.labelcolor, "#123456")
  assert_equal(style.labelalpha, 0.8)
end)
