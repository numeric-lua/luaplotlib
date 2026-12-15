local plt = require("luaplotlib")

local function pie_fig(opts)
  local fig = plt.figure()
  local options = {
    labels = { "one", "two", "three" }, autopct = true,
    labelbackgroundcolor = "#ffffff", pctbackgroundcolor = "#0f172a",
    labelbackgroundedgecolor = "#000000", pctbackgroundedgecolor = "#ffffff",
    labelhalocolor = "#ffffff", pcthalocolor = "#f8fafc",
  }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:pie({ 2, 3, 5 }, options)
  return fig
end

test("pie label and percentage halos accept separate opacity arrays", function()
  local fig = pie_fig({
    haloalphas = { 0.9, 0.9, 0.9 },
    labelhaloalphas = { 0.2, 0.4, 0.6 },
    pcthaloalphas = { 0.3, 0.5, 0.7 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="pie%-label"[^>]*stroke%-opacity="0.2"')
  assert_match(svg, 'class="pie%-label"[^>]*stroke%-opacity="0.6"')
  assert_match(svg, 'class="pie%-percent"[^>]*stroke%-opacity="0.3"')
  assert_match(svg, 'class="pie%-percent"[^>]*stroke%-opacity="0.7"')
  local pie = fig:to_scene().pie
  assert_equal(pie.labelhaloalphas[2], 0.4)
  assert_equal(pie.pcthaloalphas[3], 0.7)
  assert_error("one entry per slice", function()
    pie_fig({ labelhaloalphas = { 0.5 } })
  end)
  assert_error("one entry per slice", function()
    pie_fig({ pcthaloalphas = { 0.5 } })
  end)
  assert_error("must be <= 1", function()
    pie_fig({ labelhaloalphas = { 0.5, 2, 0.5 } })
  end)
end)

test("pie label and percentage background outlines accept opacity", function()
  local fig = pie_fig({
    labelbackgroundedgealpha = 0.8,
    labelbackgroundedgealphas = { 0.4, 0.6, 0.8 },
    pctbackgroundedgealpha = 0.9,
    pctbackgroundedgealphas = { 0.3, 0.6, 0.9 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="pie%-label%-background"[^>]*stroke="#000000" stroke%-width="1" stroke%-opacity="0.4"')
  assert_match(svg, 'class="pie%-label%-background"[^>]*stroke="#000000" stroke%-width="1" stroke%-opacity="0.8"')
  assert_match(svg, 'class="pie%-percent%-background"[^>]*stroke="#ffffff" stroke%-width="1" stroke%-opacity="0.3"')
  assert_match(svg, 'class="pie%-percent%-background"[^>]*stroke="#ffffff" stroke%-width="1" stroke%-opacity="0.9"')
  local pie = fig:to_scene().pie
  assert_equal(pie.labelbackgroundedgealpha, 0.8)
  assert_equal(pie.labelbackgroundedgealphas[2], 0.6)
  assert_equal(pie.pctbackgroundedgealpha, 0.9)
  assert_equal(pie.pctbackgroundedgealphas[3], 0.9)
  assert_error("one entry per slice", function()
    pie_fig({ labelbackgroundedgealphas = { 0.5 } })
  end)
  assert_error("one entry per slice", function()
    pie_fig({ pctbackgroundedgealphas = { 0.5 } })
  end)
  assert_error("must be <= 1", function()
    pie_fig({ labelbackgroundedgealpha = 2 })
  end)
end)

test("annotation background outlines accept edge opacity", function()
  local fig = plt.figure()
  fig:scatter({ 1, 2 }, { 2, 3 })
  fig:annotate("peak", 1, 2, {
    xytext = { 2, 4 }, backgroundcolor = "#ffffff",
    backgroundedgecolor = "#0f172a", backgroundedgealpha = 0.6,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="annotation%-background"[^>]*stroke="#0f172a" stroke%-width="1" stroke%-opacity="0.6"')
  assert_equal(fig:to_scene().annotations[1].background.edgealpha, 0.6)
  assert_error("background options require backgroundcolor", function()
    local f = plt.figure(); f:scatter({ 1 }, { 1 })
    f:annotate("x", 1, 1, { xytext = { 2, 2 },
      backgroundedgealpha = 0.5 })
  end)
  assert_error("must be <= 1", function()
    local f = plt.figure(); f:scatter({ 1 }, { 1 })
    f:annotate("x", 1, 1, { xytext = { 2, 2 },
      backgroundcolor = "#ffffff", backgroundedgealpha = 2 })
  end)
end)
