local plt = require("luaplotlib")

local function box_fig(opts)
  local fig = plt.figure()
  fig:boxplot({ { 1, 2, 3, 4, 5 }, { 2, 3, 4, 5, 6 }, { 3, 4, 5, 6, 7 } },
    opts or {})
  return fig
end

test("boxplot component styles accept per-sample arrays", function()
  local fig = box_fig({
    boxlinestyles = { "solid", "dashed", "dotted" },
    medianlinestyles = { "dashed", "dotted", "solid" },
    whiskerlinestyles = { "dotted", "solid", "dashed" },
    caplinestyles = { "solid", "dashed", "dotted" },
    boxalphas = { 0.1, 0.2, 0.3 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="box"[^>]*fill%-opacity="0.2"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="box"[^>]*fill%-opacity="0.3"[^>]*stroke%-dasharray="2 3"')
  assert_match(svg, 'class="box%-median"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="box%-median"[^>]*stroke%-dasharray="2 3"')
  assert_match(svg, 'class="box%-whisker"[^>]*stroke%-dasharray="2 3"')
  assert_match(svg, 'class="box%-whisker"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="box%-cap"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="box%-cap"[^>]*stroke%-dasharray="2 3"')
  local scene = fig:to_scene()
  assert_equal(scene.series[2].style.boxlinestyle, "dashed")
  assert_equal(scene.series[3].style.medianlinestyle, "solid")
  assert_equal(scene.series[1].style.whiskerlinestyle, "dotted")
  assert_equal(scene.series[2].style.caplinestyle, "dashed")
  assert_equal(scene.series[3].style.boxalpha, 0.3)
  assert_error("one entry per sample", function()
    box_fig({ boxlinestyles = { "solid" } })
  end)
  assert_error("must be solid", function()
    box_fig({ medianlinestyles = { "solid", "wavy", "solid" } })
  end)
  assert_error("must be <= 1", function()
    box_fig({ boxalphas = { 0.5, 2, 0.5 } })
  end)
end)
