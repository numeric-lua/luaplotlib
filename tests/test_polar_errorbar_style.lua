local plt = require("luaplotlib")

local function polar_err(opts)
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_errorbar({ 0, 1, 2 }, { 2, 3, 4 }, 0.5, opts or {})
  return fig
end

test("polar errorbar accepts error line and cap styles", function()
  local fig = polar_err({ elinestyle = "dashed", errorcapstyle = "square" })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-errorbar polar%-errorbar%-r"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="polar%-errorbar%-cap"[^>]*stroke%-linecap="square"')
  local style = fig:to_scene().polar.series[1].style
  assert_equal(style.elinestyle, "dashed")
  assert_equal(style.errorcapstyle, "square")
  assert_error("elinestyle must be solid", function()
    fig:polar_errorbar({ 0 }, { 2 }, 0.5, { elinestyle = "wavy" })
  end)
  assert_error("capstyle must be round", function()
    fig:polar_errorbar({ 0 }, { 2 }, 0.5, { errorcapstyle = "flat" })
  end)
end)

test("polar errorbar accepts error opacity", function()
  local fig = polar_err({ erroralpha = 0.35 })
  assert_match(fig:to_svg(), 'class="polar%-errorbar polar%-errorbar%-r"[^>]*stroke%-opacity="0.35"')
  assert_equal(fig:to_scene().polar.series[1].style.erroralpha, 0.35)
  assert_error("erroralpha must be <= 1", function()
    fig:polar_errorbar({ 0 }, { 2 }, 0.5, { erroralpha = 2 })
  end)
end)

test("polar errorbar accepts per-point marker colors", function()
  local fig = polar_err({
    marker = "square",
    markerfacecolor = { "#ff0000", "#00ff00", "#0000ff" },
    markeredgecolor = { "#111111", "#222222", "#333333" },
    markeredgewidth = 1.5,
  })
  local fills, edges = {}, {}
  for fill, edge in fig:to_svg():gmatch('class="marker"[^>]*fill="([^"]*)"[^>]*stroke="([^"]*)"') do
    fills[#fills + 1] = fill
    edges[#edges + 1] = edge
  end
  assert_equal(fills[1], "#ff0000")
  assert_equal(fills[3], "#0000ff")
  assert_equal(edges[2], "#222222")
  local style = fig:to_scene().polar.series[1].style
  assert_equal(style.markerfacecolors[2], "#00ff00")
  assert_equal(style.markeredgecolors[3], "#333333")
  assert_error("match the number of points", function()
    fig:polar_errorbar({ 0, 1 }, { 2, 3 }, 0.5,
      { markerfacecolor = { "#ff0000" } })
  end)
  assert_error("match the number of points", function()
    fig:polar_errorbar({ 0, 1 }, { 2, 3 }, 0.5,
      { markeredgecolor = { "#ff0000" } })
  end)
end)
