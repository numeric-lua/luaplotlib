local plt = require("luaplotlib")

local function annotation_fig(opts)
  local fig = plt.figure()
  fig:annotate("peak", 2, 3, opts or {})
  return fig
end

test("annotation background accepts radius, style, and width", function()
  local fig = annotation_fig({
    backgroundcolor = "#ffffff", backgroundedgecolor = "#ff0000",
    backgroundradius = 8, backgroundlinestyle = "dashed",
    backgroundlinewidth = 3,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="annotation%-background"[^>]*rx="8"')
  assert_match(svg, 'class="annotation%-background"[^>]*stroke="#ff0000" stroke%-width="3" stroke%-dasharray="6 4"')
  local background = fig:to_scene().annotations[1].background
  assert_equal(background.radius, 8)
  assert_equal(background.linestyle, "dashed")
  assert_equal(background.linewidth, 3)
  assert_error("must be solid", function()
    annotation_fig({ backgroundcolor = "#fff", backgroundlinestyle = "wavy" })
  end)
  assert_error("backgroundlinewidth must be >= 0", function()
    annotation_fig({ backgroundcolor = "#fff", backgroundlinewidth = -1 })
  end)
  assert_error("backgroundradius must be >= 0", function()
    annotation_fig({ backgroundcolor = "#fff", backgroundradius = -1 })
  end)
end)

test("annotation text accepts italic style and opacity", function()
  local fig = annotation_fig({
    fontstyle = "italic", textalpha = 0.4,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="annotation%-text"[^>]*font%-style="italic"')
  assert_match(svg, 'class="annotation%-text"[^>]*fill%-opacity="0.4"')
  local annotation = fig:to_scene().annotations[1]
  assert_equal(annotation.fontstyle, "italic")
  assert_equal(annotation.textalpha, 0.4)
  assert_error("fontstyle must be", function()
    annotation_fig({ fontstyle = "oblique" })
  end)
  assert_error("textalpha must be <= 1", function()
    annotation_fig({ textalpha = 2 })
  end)
end)

test("polar annotations share text and background styles", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_annotate("peak", 1, 3, {
    backgroundcolor = "#f8fafc", backgroundedgecolor = "#0f766e",
    backgroundlinestyle = "dotted", backgroundlinewidth = 2,
    backgroundradius = 5, fontstyle = "italic", textalpha = 0.7,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="annotation%-background"[^>]*rx="5"')
  assert_match(svg, 'class="annotation%-text"[^>]*font%-style="italic"')
  local annotation = fig:to_scene().annotations[1]
  assert_equal(annotation.background.radius, 5)
  assert_equal(annotation.fontstyle, "italic")
end)
