local plt = require("luaplotlib")

local function legend_fig(opts, polar)
  local fig = polar and plt.figure({ width = 480, height = 480 }) or plt.figure()
  if polar then
    fig:polar_scatter({ 0, 1 }, { 2, 3 }, { label = "points" })
  else
    fig:scatter({ 1, 2 }, { 2, 3 }, { label = "points" })
  end
  local options = { title = "series" }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:legend(options)
  return fig
end

test("legend labels and titles accept text halos", function()
  local fig = legend_fig({
    labelhalocolor = "#f8fafc", labelhalowidth = 3,
    titlehalocolor = "#0f172a", titlehalowidth = 4, haloalpha = 0.8,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="legend%-title"[^>]*paint%-order="stroke" stroke="#0f172a" stroke%-width="4" stroke%-opacity="0.8"')
  assert_match(svg, '<text[^>]*paint%-order="stroke" stroke="#f8fafc" stroke%-width="3" stroke%-opacity="0.8"[^>]*>points</text>')
  local style = fig:to_scene().legend_style
  assert_equal(style.labelhalocolor, "#f8fafc")
  assert_equal(style.labelhalowidth, 3)
  assert_equal(style.titlehalocolor, "#0f172a")
  assert_equal(style.titlehalowidth, 4)
  assert_equal(style.haloalpha, 0.8)
  assert_error("labelhalocolor must be a", function()
    legend_fig({ labelhalocolor = "123" })
  end)
  assert_error("titlehalocolor must be a", function()
    legend_fig({ titlehalocolor = "123" })
  end)
  assert_error("must be >= 0", function()
    legend_fig({ labelhalowidth = -1 })
  end)
  assert_error("must be >= 0", function()
    legend_fig({ titlehalowidth = -1 })
  end)
  assert_error("must be <= 1", function()
    legend_fig({ haloalpha = 2 })
  end)
end)

test("polar legends share text halo options", function()
  local fig = legend_fig({
    labelhalocolor = "#ecfdf5", labelhalowidth = 2,
    titlehalocolor = "#047857", titlehalowidth = 3,
  }, true)
  local svg = fig:to_svg()
  assert_match(svg, 'class="legend%-title"[^>]*stroke="#047857" stroke%-width="3"')
  assert_match(svg, '<text[^>]*stroke="#ecfdf5" stroke%-width="2"[^>]*>points</text>')
  local style = fig:to_scene().polar.legend
  assert_equal(style.labelhalocolor, "#ecfdf5")
  assert_equal(style.titlehalocolor, "#047857")
end)
