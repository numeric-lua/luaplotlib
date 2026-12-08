local plt = require("luaplotlib")

local function violin_fig(opts)
  local fig = plt.figure()
  local options = { showmeans = true, meanline = true }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:violinplot({
    { 1, 2, 2, 3, 4 }, { 2, 3, 3, 4, 5 }, { 3, 4, 4, 5, 6 },
  }, options)
  return fig
end

test("violin component styles accept per-sample arrays", function()
  local fig = violin_fig({
    medianlinestyles = { "solid", "dashed", "dotted" },
    quartilelinestyles = { "dotted", "solid", "dashed" },
    centerlinestyles = { "dashed", "dotted", "solid" },
    meanlinestyles = { "solid", "dashed", "dotted" },
    bodyalphas = { 0.2, 0.4, 0.6 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="violin%-body"[^>]*fill%-opacity="0.2"')
  assert_match(svg, 'class="violin%-body"[^>]*fill%-opacity="0.6"')
  assert_match(svg, 'class="violin%-median"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="violin%-median"[^>]*stroke%-dasharray="2 3"')
  assert_match(svg, 'class="violin%-quartile"[^>]*stroke%-dasharray="2 3"')
  assert_match(svg, 'class="violin%-quartile"[^>]*stroke%-dasharray="3 2"')
  assert_match(svg, 'class="violin%-center"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="violin%-center"[^>]*stroke%-dasharray="2 3"')
  assert_match(svg, 'class="violin%-mean%-line"[^>]*stroke%-dasharray="4 2"')
  assert_match(svg, 'class="violin%-mean%-line"[^>]*stroke%-dasharray="2 3"')
  local scene = fig:to_scene()
  assert_equal(scene.series[2].style.medianlinestyle, "dashed")
  assert_equal(scene.series[3].style.quartilelinestyle, "dashed")
  assert_equal(scene.series[1].style.centerlinestyle, "dashed")
  assert_equal(scene.series[2].style.meanlinestyle, "dashed")
  assert_equal(scene.series[3].style.bodyalpha, 0.6)
  assert_error("one entry per sample", function()
    violin_fig({ medianlinestyles = { "solid" } })
  end)
  assert_error("must be solid", function()
    violin_fig({ meanlinestyles = { "solid", "wavy", "solid" } })
  end)
  assert_error("must be <= 1", function()
    violin_fig({ bodyalphas = { 0.5, 2, 0.5 } })
  end)
end)
