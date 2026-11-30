local plt = require("luaplotlib")

local function fig_with_legend(opts)
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 1, 2 }, { label = "alpha" })
  fig:plot({ 1, 2 }, { 2, 1 }, { label = "beta" })
  fig:legend(opts or {})
  return fig
end

local function frame_attr(fig, name)
  local svg = fig:to_svg()
  local tag = svg:match('<rect class="legend%-frame"[^>]*/>')
  return tonumber(tag and tag:match(name .. '="([%d%.%-]+)"'))
end

test("legend accepts label spacing", function()
  local base = fig_with_legend({ loc = "upper left" })
  local spaced = fig_with_legend({ loc = "upper left", labelspacing = 24 })
  assert_true(frame_attr(spaced, "height") > frame_attr(base, "height"))
  assert_equal(spaced:to_scene().legend_style.labelspacing, 24)
  assert_error("labelspacing must be >= 0", function()
    spaced:legend({ labelspacing = -1 })
  end)
end)

test("legend accepts column spacing", function()
  local base = fig_with_legend({ loc = "upper left", ncol = 2 })
  local spaced = fig_with_legend({
    loc = "upper left", ncol = 2, columnspacing = 30,
  })
  assert_true(frame_attr(spaced, "width") > frame_attr(base, "width"))
  assert_equal(spaced:to_scene().legend_style.columnspacing, 30)
  assert_error("columnspacing must be >= 0", function()
    spaced:legend({ columnspacing = -1 })
  end)
end)

test("legend accepts handle-to-text padding", function()
  local fig = fig_with_legend({ loc = "upper left", handletextpad = 20 })
  local svg = fig:to_svg()
  assert_match(svg, 'font%-size="11" fill="#222222"%s*>alpha</text>')
  assert_equal(fig:to_scene().legend_style.handletextpad, 20)
  assert_error("handletextpad must be >= 0", function()
    fig:legend({ handletextpad = -1 })
  end)
end)

test("legend accepts border axes padding", function()
  local base = fig_with_legend({ loc = "upper left" })
  local padded = fig_with_legend({ loc = "upper left", borderaxespad = 30 })
  assert_true(frame_attr(padded, "x") > frame_attr(base, "x"))
  assert_true(frame_attr(padded, "y") > frame_attr(base, "y"))
  assert_equal(padded:to_scene().legend_style.borderaxespad, 30)
  assert_error("borderaxespad must be >= 0", function()
    padded:legend({ borderaxespad = -1 })
  end)
end)

test("legend accepts title padding", function()
  local base = fig_with_legend({ loc = "upper left", title = "T" })
  local padded = fig_with_legend({
    loc = "upper left", title = "T", titlepad = 20,
  })
  assert_true(frame_attr(padded, "height") > frame_attr(base, "height"))
  assert_equal(padded:to_scene().legend_style.titlepad, 20)
  assert_error("titlepad must be >= 0", function()
    padded:legend({ titlepad = -1 })
  end)
end)
