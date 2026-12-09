local plt = require("luaplotlib")

local function legend_fig(opts)
  local fig = plt.figure()
  fig:scatter({ 1, 2 }, { 2, 3 }, {
    label = "points", color = "#1f77b4", edgecolor = "#ffffff",
  })
  fig:legend({ title = "series", handleedgecolor = "#000000", opts = opts })
  return fig
end

test("legend accepts title style, frame style, and handle outline controls", function()
  local fig = plt.figure()
  fig:scatter({ 1, 2 }, { 2, 3 }, {
    label = "points", color = "#1f77b4", edgecolor = "#ffffff",
  })
  fig:legend({
    title = "series", handleedgecolor = "#000000",
    title_fontstyle = "italic", framelinestyle = "dashed", framecorner = 7,
    handleedgewidth = 3, handleedgealpha = 0.4,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="legend%-title"[^>]*font%-style="italic"')
  assert_match(svg, 'class="legend%-frame"[^>]*rx="7"')
  assert_match(svg, 'class="legend%-frame"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, '<circle [^>]*stroke="#000000" stroke%-width="3" stroke%-opacity="0.4"')
  local style = fig:to_scene().legend_style
  assert_equal(style.title_fontstyle, "italic")
  assert_equal(style.framelinestyle, "dashed")
  assert_equal(style.framecorner, 7)
  assert_equal(style.handleedgewidth, 3)
  assert_equal(style.handleedgealpha, 0.4)
  assert_error("title_fontstyle must be", function()
    fig:legend({ title_fontstyle = "oblique" })
  end)
  assert_error("framelinestyle must be", function()
    fig:legend({ framelinestyle = "wavy" })
  end)
  assert_error("framecorner must be >= 0", function()
    fig:legend({ framecorner = -1 })
  end)
  assert_error("handleedgewidth must be >= 0", function()
    fig:legend({ handleedgewidth = -1 })
  end)
  assert_error("handleedgealpha must be <= 1", function()
    fig:legend({ handleedgealpha = 2 })
  end)
end)

test("polar legends share title/frame/handle styles", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_scatter({ 0, 1 }, { 2, 3 }, {
    label = "points", color = "#1f77b4", edgecolor = "#ffffff",
  })
  fig:legend({
    title = "series", handleedgecolor = "#000000",
    title_fontstyle = "italic", framelinestyle = "dotted", framecorner = 6,
    handleedgewidth = 2, handleedgealpha = 0.5,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="legend%-title"[^>]*font%-style="italic"')
  assert_match(svg, 'class="legend%-frame"[^>]*rx="6"')
  assert_match(svg, 'class="legend%-frame"[^>]*stroke%-dasharray="2 3"')
  assert_match(svg, '<circle [^>]*stroke="#000000" stroke%-width="2" stroke%-opacity="0.5"')
  local style = fig:to_scene().polar.legend
  assert_equal(style.title_fontstyle, "italic")
  assert_equal(style.framecorner, 6)
  assert_equal(style.handleedgewidth, 2)
end)
