local plt = require("luaplotlib")

local function violin_fig(opts)
  local fig = plt.figure()
  local options = { showmeans = true }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:violinplot({
    { 1, 2, 2, 3, 4 }, { 2, 3, 3, 4, 5 }, { 3, 4, 4, 5, 6 },
  }, options)
  return fig
end

test("violin extrema and mean markers accept per-sample styles", function()
  local fig = violin_fig({
    extremamarker = { "square", "diamond", "triangle" },
    extremaedgecolors = { "#ff0000", "#00ff00", "#0000ff" },
    extremaalphas = { 0.3, 0.6, 0.9 }, extremaedgewidth = 2,
    meanmarkeredgecolors = { "#111111", "#222222", "#333333" },
    meanmarkerangles = { 0, 15, 30 },
  })
  local svg = fig:to_svg()
  assert_match(svg, '<rect class="violin%-extrema"[^>]*fill%-opacity="0.3"')
  assert_match(svg, 'class="violin%-extrema"[^>]*stroke="#ff0000" stroke%-width="[^"]*" stroke%-opacity="0.3"')
  assert_match(svg, 'class="violin%-extrema"[^>]*stroke="#0000ff" stroke%-width="[^"]*" stroke%-opacity="0.9"')
  assert_match(svg, 'class="violin%-mean%-marker"[^>]*stroke="#111111"')
  assert_match(svg, 'rotate%(30 ')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.extremamarker, "square")
  assert_equal(scene.series[2].style.extremaedgecolor, "#00ff00")
  assert_equal(scene.series[3].style.extremaalpha, 0.9)
  assert_equal(scene.series[2].style.meanmarkeredgecolor, "#222222")
  assert_equal(scene.series[3].style.meanmarkerangle, 30)
  assert_error("one entry per sample", function()
    violin_fig({ extremamarker = { "circle" } })
  end)
  assert_error("one entry per sample", function()
    violin_fig({ extremaedgecolors = { "#ffffff" } })
  end)
  assert_error("must be <= 1", function()
    violin_fig({ extremaalphas = { 0.5, 2, 0.5 } })
  end)
  assert_error("one entry per sample", function()
    violin_fig({ meanmarkerangles = { 0 } })
  end)
end)
