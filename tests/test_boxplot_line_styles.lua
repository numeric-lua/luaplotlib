local plt = require("luaplotlib")

local function box_fig(opts)
  local fig = plt.figure()
  fig:boxplot({ { 1, 2, 3, 4, 5 }, { 2, 3, 4, 5, 6 } }, opts or {})
  return fig
end

test("boxplot element lines accept independent styles", function()
  local fig = box_fig({
    boxlinestyle = "dashed", medianlinestyle = "dotted",
    whiskerlinestyle = "solid", caplinestyle = "dotted",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="box"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="box%-median"[^>]*stroke%-dasharray="2 3"')
  assert_match(svg, 'class="box%-whisker"[^>]*stroke%-width="[^"]*"/>')
  assert_match(svg, 'class="box%-cap"[^>]*stroke%-dasharray="2 3"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.boxlinestyle, "dashed")
  assert_equal(style.medianlinestyle, "dotted")
  assert_equal(style.whiskerlinestyle, "solid")
  assert_equal(style.caplinestyle, "dotted")
  assert_error("must be solid", function()
    box_fig({ boxlinestyle = "wavy" })
  end)
  assert_error("must be solid", function()
    box_fig({ medianlinestyle = "wavy" })
  end)
end)

test("boxplot body opacity can be styled independently", function()
  local fig = box_fig({ boxalpha = 0.1 })
  assert_match(fig:to_svg(), 'class="box"[^>]*fill%-opacity="0.1"')
  assert_equal(fig:to_scene().series[1].style.boxalpha, 0.1)
  assert_error("boxalpha must be <= 1", function()
    box_fig({ boxalpha = 2 })
  end)
end)
