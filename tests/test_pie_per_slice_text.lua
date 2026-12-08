local plt = require("luaplotlib")

local function pie_fig(opts)
  local fig = plt.figure()
  fig:pie({ 2, 3, 5 }, opts or {})
  return fig
end

test("pie text styles and opacity accept per-slice arrays", function()
  local fig = pie_fig({
    labels = { "a", "b", "c" }, autopct = "%.0f%%",
    labelfontstyles = { "italic", "normal", "italic" },
    labelalphas = { 0.3, 0.6, 0.9 },
    pctfontstyles = { "normal", "italic", "normal" },
    pctalphas = { 0.4, 0.7, 1 },
  })
  local svg = fig:to_svg()
  local label_styles = {}
  for value in svg:gmatch('class="pie%-label"[^>]*font%-style="([^"]*)"') do
    label_styles[#label_styles + 1] = value
  end
  assert_equal(#label_styles, 2)
  assert_equal(label_styles[1], "italic")
  assert_equal(label_styles[2], "italic")
  assert_match(svg, 'class="pie%-label"[^>]*fill%-opacity="0.3"')
  assert_match(svg, 'class="pie%-label"[^>]*fill%-opacity="0.6"')
  assert_match(svg, 'class="pie%-label"[^>]*fill%-opacity="0.9"')
  assert_match(svg, 'class="pie%-percent"[^>]*font%-style="italic"')
  assert_match(svg, 'class="pie%-percent"[^>]*fill%-opacity="0.4"')
  assert_match(svg, 'class="pie%-percent"[^>]*fill%-opacity="0.7"')
  local pie = fig:to_scene().pie
  assert_equal(pie.labelfontstyles[1], "italic")
  assert_equal(pie.labelalphas[2], 0.6)
  assert_equal(pie.pctfontstyles[2], "italic")
  assert_equal(pie.pctalphas[3], 1)
  assert_error("one entry per slice", function()
    pie_fig({ labelalphas = { 0.5 } })
  end)
  assert_error("must be normal or italic", function()
    pie_fig({ labelfontstyles = { "normal", "oblique", "normal" } })
  end)
  assert_error("must be <= 1", function()
    pie_fig({ pctalphas = { 0.5, 2, 0.5 } })
  end)
  assert_error("pctfontstyles must be normal or italic", function()
    pie_fig({ pctfontstyles = { "normal", "normal", "oblique" } })
  end)
end)

test("pie wedge edge opacity accepts per-slice values", function()
  local fig = pie_fig({ edgealphas = { 0.2, 0.6, 1 } })
  local svg = fig:to_svg()
  assert_match(svg, 'class="pie%-slice"[^>]*stroke%-opacity="0.2"')
  assert_match(svg, 'class="pie%-slice"[^>]*stroke%-opacity="0.6"')
  assert_equal(fig:to_scene().pie.edgealphas[3], 1)
  assert_error("one entry per slice", function()
    pie_fig({ edgealphas = { 0.5 } })
  end)
  assert_error("must be <= 1", function()
    pie_fig({ edgealphas = { 0.5, 0.5, 2 } })
  end)
end)
