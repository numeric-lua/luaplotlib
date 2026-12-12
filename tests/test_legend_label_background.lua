local plt = require("luaplotlib")

local function legend_fig(opts, polar, markerfirst)
  local fig = polar and plt.figure({ width = 480, height = 480 }) or plt.figure()
  if polar then
    fig:polar_scatter({ 0, 1 }, { 2, 3 }, { label = "points" })
  else
    fig:scatter({ 1, 2 }, { 2, 3 }, { label = "points" })
  end
  local options = { title = "series", markerfirst = markerfirst }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:legend(options)
  return fig
end

test("legend labels accept styled background boxes", function()
  local fig = legend_fig({
    labelbackgroundcolor = "#fff7ed", labelbackgroundalpha = 0.8,
    labelbackgroundpad = 4, labelbackgroundcorner = 5,
    labelbackgroundedgecolor = "#c2410c", labelbackgroundedgewidth = 2,
  }, false, false)
  local svg = fig:to_svg()
  assert_match(svg, 'class="legend%-label%-background"[^>]*rx="5" fill="#fff7ed" fill%-opacity="0.8" stroke="#c2410c" stroke%-width="2"')
  local style = fig:to_scene().legend_style
  assert_equal(style.labelbackgroundcolor, "#fff7ed")
  assert_equal(style.labelbackgroundalpha, 0.8)
  assert_equal(style.labelbackgroundpad, 4)
  assert_equal(style.labelbackgroundcorner, 5)
  assert_equal(style.labelbackgroundedgecolor, "#c2410c")
  assert_equal(style.labelbackgroundedgewidth, 2)
  assert_error("labelbackgroundcolor must be a", function()
    legend_fig({ labelbackgroundcolor = "123" })
  end)
  assert_error("must be <= 1", function()
    legend_fig({ labelbackgroundalpha = 2 })
  end)
  assert_error("must be >= 0", function()
    legend_fig({ labelbackgroundpad = -1 })
  end)
  assert_error("must be >= 0", function()
    legend_fig({ labelbackgroundcorner = -1 })
  end)
  assert_error("labelbackgroundedgecolor must be a", function()
    legend_fig({ labelbackgroundedgecolor = "123" })
  end)
  assert_error("must be >= 0", function()
    legend_fig({ labelbackgroundedgewidth = -1 })
  end)
end)

test("polar legends share label background options", function()
  local fig = legend_fig({
    labelbackgroundcolor = "#ecfdf5", labelbackgroundcorner = 4,
    labelbackgroundedgecolor = "#047857",
  }, true, true)
  assert_match(fig:to_svg(), 'class="legend%-label%-background"[^>]*rx="4" fill="#ecfdf5"')
  local style = fig:to_scene().polar.legend
  assert_equal(style.labelbackgroundcolor, "#ecfdf5")
  assert_equal(style.labelbackgroundcorner, 4)
  assert_equal(style.labelbackgroundedgecolor, "#047857")
end)
