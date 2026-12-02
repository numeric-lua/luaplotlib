local plt = require("luaplotlib")

local function fig_err(opts)
  local fig = plt.figure()
  fig:errorbar({ 1, 2 }, { 2, 4 }, { 0.5, 0.5 }, nil, opts or {})
  return fig
end

test("errorbar accepts error line styles and cap styles", function()
  local fig = fig_err({ elinestyle = "dashed", errorcapstyle = "square" })
  local svg = fig:to_svg()
  assert_match(svg, 'class="errorbar"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="errorbar%-cap"[^>]*stroke%-linecap="square"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.elinestyle, "dashed")
  assert_equal(style.errorcapstyle, "square")
  assert_error("elinestyle must be solid", function()
    fig:errorbar({ 1 }, { 2 }, 0.5, nil, { elinestyle = "wavy" })
  end)
  assert_error("capstyle must be round", function()
    fig:errorbar({ 1 }, { 2 }, 0.5, nil, { errorcapstyle = "flat" })
  end)
end)

test("errorbar accepts error opacity", function()
  local fig = fig_err({ erroralpha = 0.4 })
  assert_match(fig:to_svg(), 'class="errorbar"[^>]*stroke%-opacity="0.4"')
  assert_equal(fig:to_scene().series[1].style.erroralpha, 0.4)
  assert_error("erroralpha must be <= 1", function()
    fig:errorbar({ 1 }, { 2 }, 0.5, nil, { erroralpha = 2 })
  end)
end)

test("errorbar accepts per-point marker face colors", function()
  local fig = fig_err({
    marker = "square", markerfacecolor = { "#ff0000", "#00ff00" },
  })
  local fills = {}
  for fill in fig:to_svg():gmatch('class="marker"[^>]*fill="([^"]*)"') do
    fills[#fills + 1] = fill
  end
  assert_equal(fills[1], "#ff0000")
  assert_equal(fills[2], "#00ff00")
  assert_equal(fig:to_scene().series[1].style.markerfacecolors[2], "#00ff00")
  assert_error("match the number of points", function()
    fig:errorbar({ 1, 2 }, { 2, 3 }, 0.5, nil,
      { markerfacecolor = { "#ff0000" } })
  end)
end)

test("errorbar accepts per-point marker edge colors", function()
  local fig = fig_err({
    markeredgecolor = { "#0000ff", "#ff00ff" },
    markeredgewidth = 1.5,
  })
  local edges = {}
  for edge in fig:to_svg():gmatch('class="marker"[^>]*stroke="([^"]*)"') do
    edges[#edges + 1] = edge
  end
  assert_equal(edges[1], "#0000ff")
  assert_equal(edges[2], "#ff00ff")
  assert_equal(fig:to_scene().series[1].style.markeredgecolors[1], "#0000ff")
  assert_error("match the number of points", function()
    fig:errorbar({ 1, 2 }, { 2, 3 }, 0.5, nil,
      { markeredgecolor = { "#ff0000" } })
  end)
end)
