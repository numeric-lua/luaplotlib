local plt = require("luaplotlib")

local function pie_fig(opts)
  local fig = plt.figure()
  fig:pie({ 2, 3, 5 }, opts or {})
  return fig
end

test("pie labels and percentages accept italic style and opacity", function()
  local fig = pie_fig({
    labels = { "a", "b", "c" }, autopct = "%.0f%%",
    labelfontstyle = "italic", labelalpha = 0.6,
    pctfontstyle = "italic", pctalpha = 0.7,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="pie%-label"[^>]*font%-style="italic"')
  assert_match(svg, 'class="pie%-label"[^>]*fill%-opacity="0.6"')
  assert_match(svg, 'class="pie%-percent"[^>]*font%-style="italic"')
  assert_match(svg, 'class="pie%-percent"[^>]*fill%-opacity="0.7"')
  local scene = fig:to_scene()
  assert_equal(scene.pie.labelfontstyle, "italic")
  assert_equal(scene.pie.labelalpha, 0.6)
  assert_equal(scene.pie.pctfontstyle, "italic")
  assert_equal(scene.pie.pctalpha, 0.7)
  assert_error("labelfontstyle must be", function()
    pie_fig({ labels = { "a", "b", "c" }, labelfontstyle = "oblique" })
  end)
  assert_error("pctfontstyle must be", function()
    pie_fig({ autopct = true, pctfontstyle = "oblique" })
  end)
  assert_error("labelalpha must be <= 1", function()
    pie_fig({ labels = { "a", "b", "c" }, labelalpha = 2 })
  end)
  assert_error("pctalpha must be <= 1", function()
    pie_fig({ autopct = true, pctalpha = 2 })
  end)
end)

test("pie slice outlines accept independent opacity", function()
  local fig = pie_fig({ edgealpha = 0.4 })
  assert_match(fig:to_svg(),
    'class="pie%-slice"[^>]*stroke%-opacity="0.4"')
  assert_equal(fig:to_scene().pie.edgealpha, 0.4)
  assert_error("edgealpha must be <= 1", function()
    pie_fig({ edgealpha = 2 })
  end)
end)
