local plt = require("luaplotlib")

local function annotate_fig(opts)
  local fig = plt.figure()
  fig:scatter({ 1, 2 }, { 2, 3 })
  local options = { xytext = { 2, 4 } }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:annotate("peak", 1, 2, options)
  return fig
end

test("annotations accept text halos", function()
  local fig = annotate_fig({
    halocolor = "#fff7ed", halowidth = 3, haloalpha = 0.8,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="annotation%-text"[^>]*paint%-order="stroke" stroke="#fff7ed" stroke%-width="3" stroke%-opacity="0.8"')
  local scene = fig:to_scene().annotations[1]
  assert_equal(scene.halocolor, "#fff7ed")
  assert_equal(scene.halowidth, 3)
  assert_equal(scene.haloalpha, 0.8)
  assert_equal(scene.style.halocolor, "#fff7ed")
  assert_error("halocolor must be a", function()
    annotate_fig({ halocolor = "123" })
  end)
  assert_error("must be >= 0", function()
    annotate_fig({ halowidth = -1 })
  end)
  assert_error("must be <= 1", function()
    annotate_fig({ haloalpha = 2 })
  end)
end)

test("annotation arrow heads accept outlines", function()
  local fig = annotate_fig({
    arrow = { headedgecolor = "#0f172a", headedgewidth = 2 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="annotation%-arrow%-head"[^>]*stroke="#0f172a" stroke%-width="2"')
  local arrow = fig:to_scene().annotations[1].arrow
  assert_equal(arrow.headedgecolor, "#0f172a")
  assert_equal(arrow.headedgewidth, 2)
  assert_error("headedgecolor must be a", function()
    annotate_fig({ arrow = { headedgecolor = "123" } })
  end)
  assert_error("must be >= 0", function()
    annotate_fig({ arrow = { headedgewidth = -1 } })
  end)
end)
