local plt = require("luaplotlib")

local function legend_fig(opts, polar)
  local fig = polar and plt.figure({ width = 480, height = 480 }) or plt.figure()
  if polar then
    fig:polar({ 0, 1 }, { 2, 3 }, { label = "line" })
    fig:polar_scatter({ 0, 1 }, { 3, 2 }, { label = "points" })
  else
    fig:plot({ 1, 2 }, { 2, 3 }, { label = "line" })
    fig:scatter({ 1, 2 }, { 3, 2 }, { label = "points" })
  end
  local options = { title = "series" }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:legend(options)
  return fig
end

test("legend label backgrounds accept per-entry arrays", function()
  local fig = legend_fig({
    labelbackgroundcolors = { "#fef3c7", "#e0f2fe" },
    labelbackgroundalphas = { 0.3, 0.8 },
    labelbackgroundpads = { 1, 3 },
    labelbackgroundcorners = { 2, 5 },
    labelbackgroundedgecolors = { "#b45309", "#1d4ed8" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="legend%-label%-background"[^>]*rx="2" fill="#fef3c7" fill%-opacity="0.3" stroke="#b45309"')
  assert_match(svg, 'class="legend%-label%-background"[^>]*rx="5" fill="#e0f2fe" fill%-opacity="0.8" stroke="#1d4ed8"')
  local style = fig:to_scene().legend_style
  assert_equal(style.labelbackgroundcolors[1], "#fef3c7")
  assert_equal(style.labelbackgroundalphas[2], 0.8)
  assert_equal(style.labelbackgroundpads[2], 3)
  assert_equal(style.labelbackgroundcorners[2], 5)
  assert_equal(style.labelbackgroundedgecolors[1], "#b45309")
  assert_error("one entry per label", function()
    legend_fig({ labelbackgroundcolors = { "#ffffff" } })
  end)
  assert_error("one entry per label", function()
    legend_fig({ labelbackgroundpads = { 1 } })
  end)
  assert_error("must be <= 1", function()
    legend_fig({ labelbackgroundalphas = { 0.5, 2 } })
  end)
  assert_error("must be >= 0", function()
    legend_fig({ labelbackgroundcorners = { 1, -1 } })
  end)
end)

test("polar legend label background arrays are exported", function()
  local fig = legend_fig({
    labelbackgroundcolors = { "#ecfdf5", "#eff6ff" },
    labelbackgroundcorners = { 3, 4 },
  }, true)
  local svg = fig:to_svg()
  assert_match(svg, 'rx="3" fill="#ecfdf5"')
  assert_match(svg, 'rx="4" fill="#eff6ff"')
  local style = fig:to_scene().polar.legend
  assert_equal(style.labelbackgroundcolors[2], "#eff6ff")
  assert_equal(style.labelbackgroundcorners[2], 4)
end)
