local plt = require("luaplotlib")

local function pie_fig(opts)
  local fig = plt.figure()
  local options = { labels = { "one", "two", "three" }, autopct = true,
    labelbackgroundcolor = "#ffffff", pctbackgroundcolor = "#0f172a",
    labelbackgroundedgecolor = "#000000",
    pctbackgroundedgecolor = "#ffffff" }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:pie({ 2, 3, 5 }, options)
  return fig
end

test("pie label and percentage background edge widths accept arrays", function()
  local fig = pie_fig({
    labelbackgroundedgewidths = { 1, 2, 3 },
    pctbackgroundedgewidths = { 4, 5, 6 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="pie%-label%-background"[^>]*stroke="#000000" stroke%-width="1"')
  assert_match(svg, 'class="pie%-label%-background"[^>]*stroke="#000000" stroke%-width="3"')
  assert_match(svg, 'class="pie%-percent%-background"[^>]*stroke="#ffffff" stroke%-width="4"')
  assert_match(svg, 'class="pie%-percent%-background"[^>]*stroke="#ffffff" stroke%-width="6"')
  local pie = fig:to_scene().pie
  assert_equal(pie.labelbackgroundedgewidths[2], 2)
  assert_equal(pie.pctbackgroundedgewidths[3], 6)
  assert_error("one entry per slice", function()
    pie_fig({ labelbackgroundedgewidths = { 1 } })
  end)
  assert_error("one entry per slice", function()
    pie_fig({ pctbackgroundedgewidths = { 1 } })
  end)
  assert_error("must be >= 0", function()
    pie_fig({ labelbackgroundedgewidths = { 1, -1, 1 } })
  end)
end)

local function legend_fig(opts, polar)
  local fig = plt.figure()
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

test("legend label halos and background edge widths accept arrays", function()
  local fig = legend_fig({
    labelhalocolors = { "#ff0000", "#0000ff" },
    labelhalowidths = { 1, 3 },
    labelhaloalphas = { 0.4, 0.8 },
    labelbackgroundedgewidths = { 2, 4 },
    labelbackgroundcolor = "#ffffff",
    labelbackgroundedgecolor = "#000000",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'paint%-order="stroke" stroke="#ff0000" stroke%-width="1" stroke%-opacity="0.4"')
  assert_match(svg, 'paint%-order="stroke" stroke="#0000ff" stroke%-width="3" stroke%-opacity="0.8"')
  assert_match(svg, 'class="legend%-label%-background"[^>]*stroke="#000000" stroke%-width="2"')
  local style = fig:to_scene().legend_style
  assert_equal(style.labelhalocolors[2], "#0000ff")
  assert_equal(style.labelhalowidths[2], 3)
  assert_equal(style.labelbackgroundedgewidths[1], 2)
  assert_error("one entry per label", function()
    legend_fig({ labelhalocolors = { "#ff0000" } })
  end)
  assert_error("one entry per label", function()
    legend_fig({ labelhalowidths = { 1 } })
  end)
  assert_error("one entry per label", function()
    legend_fig({ labelbackgroundedgewidths = { 1 } })
  end)
  assert_error("must be >= 0", function()
    legend_fig({ labelhalowidths = { 1, -1 } })
  end)
  assert_error("must be >= 0", function()
    legend_fig({ labelbackgroundedgewidths = { 1, -1 } })
  end)
end)

test("polar legend label halo arrays are exported and rendered", function()
  local fig = legend_fig({
    labelhalocolors = { "#ff0000", "#0000ff" },
    labelhalowidths = { 1, 3 },
    labelbackgroundedgewidths = { 2, 4 },
    labelbackgroundcolor = "#ffffff",
    labelbackgroundedgecolor = "#000000",
  }, true)
  local svg = fig:to_svg()
  assert_match(svg, 'paint%-order="stroke" stroke="#ff0000" stroke%-width="1"')
  assert_match(svg, 'paint%-order="stroke" stroke="#0000ff" stroke%-width="3"')
  local style = fig:to_scene().polar.legend
  assert_equal(style.labelhalocolors[2], "#0000ff")
  assert_equal(style.labelhalowidths[2], 3)
  assert_equal(style.labelbackgroundedgewidths[2], 4)
end)
