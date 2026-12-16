local plt = require("luaplotlib")

local function annotation_fig(opts, polar)
  local fig = plt.figure({ width = 480, height = 480 })
  if polar then
    fig:polar_scatter({ 0, 1 }, { 3, 2 })
    local options = { xytext = { 1, 4 } }
    for key, value in pairs(opts or {}) do options[key] = value end
    fig:annotate("peak", 0, 3, options)
  else
    fig:scatter({ 1, 2 }, { 2, 3 })
    local options = { xytext = { 2, 4 } }
    for key, value in pairs(opts or {}) do options[key] = value end
    fig:annotate("peak", 1, 2, options)
  end
  return fig
end

local function check(fig, polar)
  local svg = fig:to_svg()
  assert_match(svg, 'class="annotation%-arrow"[^>]*stroke%-opacity="0.4"')
  assert_match(svg, 'class="annotation%-arrow%-head"[^>]*fill="#00ff00" fill%-opacity="0.3" stroke="#0000ff" stroke%-width="2" stroke%-opacity="0.5"')
  local scene = fig:to_scene()
  local arrow = polar and scene.annotations[1].arrow or scene.annotations[1].arrow
  assert_equal(arrow.headcolor, "#00ff00")
  assert_equal(arrow.headalpha, 0.6)
  assert_equal(arrow.headfillalpha, 0.3)
  assert_equal(arrow.headedgealpha, 0.5)
  assert_equal(arrow.shaftalpha, 0.4)
end

test("Cartesian annotation arrows accept scalar shaft/head styles", function()
  local fig = annotation_fig({
    arrow = {
      shaftalpha = 0.4, headcolor = "#00ff00", headalpha = 0.6,
      headfillalpha = 0.3, headedgecolor = "#0000ff", headedgewidth = 2,
      headedgealpha = 0.5,
    },
  })
  check(fig, false)
  assert_error("must be a #RGB", function()
    annotation_fig({ arrow = { headcolor = "123" } })
  end)
  assert_error("must be <= 1", function()
    annotation_fig({ arrow = { headalpha = 2 } })
  end)
  assert_error("must be <= 1", function()
    annotation_fig({ arrow = { headfillalpha = 2 } })
  end)
  assert_error("must be <= 1", function()
    annotation_fig({ arrow = { headedgealpha = 2 } })
  end)
  assert_error("must be <= 1", function()
    annotation_fig({ arrow = { shaftalpha = 2 } })
  end)
end)

test("polar annotation arrows accept scalar shaft/head styles", function()
  local fig = annotation_fig({
    arrow = {
      shaftalpha = 0.4, headcolor = "#00ff00", headalpha = 0.6,
      headfillalpha = 0.3, headedgecolor = "#0000ff", headedgewidth = 2,
      headedgealpha = 0.5,
    },
  }, true)
  check(fig, true)
end)
