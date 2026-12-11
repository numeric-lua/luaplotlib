local plt = require("luaplotlib")

local function legend_fig(opts, polar)
  local fig = polar and plt.figure({ width = 480, height = 480 }) or plt.figure()
  if polar then
    fig:polar({ 0, 1 }, { 2, 3 }, { label = "points" })
  else
    fig:scatter({ 1, 2 }, { 2, 3 }, { label = "points" })
  end
  local options = { title = "series" }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:legend(options)
  return fig
end

test("legend title accepts a styled background box", function()
  local fig = legend_fig({
    title_backgroundcolor = "#fff7ed", title_backgroundalpha = 0.8,
    title_backgroundpad = 4, title_backgroundcorner = 5,
    title_backgroundedgecolor = "#c2410c", title_backgroundedgewidth = 2,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="legend%-title%-background"[^>]*rx="5" fill="#fff7ed" fill%-opacity="0.8" stroke="#c2410c" stroke%-width="2"')
  local style = fig:to_scene().legend_style
  assert_equal(style.title_backgroundcolor, "#fff7ed")
  assert_equal(style.title_backgroundalpha, 0.8)
  assert_equal(style.title_backgroundpad, 4)
  assert_equal(style.title_backgroundcorner, 5)
  assert_equal(style.title_backgroundedgecolor, "#c2410c")
  assert_equal(style.title_backgroundedgewidth, 2)
  assert_error("title_backgroundcolor must be a", function()
    legend_fig({ title_backgroundcolor = "123" })
  end)
  assert_error("must be <= 1", function()
    legend_fig({ title_backgroundalpha = 2 })
  end)
  assert_error("must be >= 0", function()
    legend_fig({ title_backgroundpad = -1 })
  end)
  assert_error("must be >= 0", function()
    legend_fig({ title_backgroundcorner = -1 })
  end)
  assert_error("title_backgroundedgecolor must be a", function()
    legend_fig({ title_backgroundedgecolor = "123" })
  end)
  assert_error("must be >= 0", function()
    legend_fig({ title_backgroundedgewidth = -1 })
  end)
end)

test("polar legends share the title background options", function()
  local fig = legend_fig({
    title_backgroundcolor = "#ecfdf5", title_backgroundcorner = 4,
    title_backgroundedgecolor = "#047857",
  }, true)
  assert_match(fig:to_svg(), 'class="legend%-title%-background"[^>]*rx="4" fill="#ecfdf5"')
  local style = fig:to_scene().polar.legend
  assert_equal(style.title_backgroundcolor, "#ecfdf5")
  assert_equal(style.title_backgroundcorner, 4)
  assert_equal(style.title_backgroundedgecolor, "#047857")
end)
