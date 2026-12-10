local plt = require("luaplotlib")

local function box_fig(opts)
  local fig = plt.figure()
  local options = { showmeans = true, meanline = false, meanmarker = "square" }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:boxplot({ { 1, 2, 3, 4 }, { 2, 3, 4, 5 }, { 3, 4, 5, 6 } }, options)
  return fig
end

test("boxplot mean markers accept outline, opacity, and rotation arrays", function()
  local fig = box_fig({
    meanmarkeredgecolors = { "#ff0000", "#00ff00", "#0000ff" },
    meanmarkeredgewidths = { 1, 2, 3 },
    meanmarkeralphas = { 0.3, 0.6, 0.9 },
    meanmarkerangle = 10, meanmarkerangles = { 0, 15, 30 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="box%-mean%-marker"[^>]*stroke="#ff0000" stroke%-width="1" stroke%-opacity="0.3"')
  assert_match(svg, 'class="box%-mean%-marker"[^>]*stroke="#0000ff" stroke%-width="3" stroke%-opacity="0.9"')
  assert_match(svg, 'class="box%-mean%-marker"[^>]*fill%-opacity="0.3"')
  assert_match(svg, 'rotate%(30 ')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.meanmarkeredgecolor, "#ff0000")
  assert_equal(scene.series[2].style.meanmarkeredgewidth, 2)
  assert_equal(scene.series[3].style.meanmarkeralpha, 0.9)
  assert_equal(scene.series[2].style.meanmarkerangle, 15)
  assert_error("one entry per sample", function()
    box_fig({ meanmarkeredgecolors = { "#ffffff" } })
  end)
  assert_error("one entry per sample", function()
    box_fig({ meanmarkeredgewidths = { 1 } })
  end)
  assert_error("must be <= 1", function()
    box_fig({ meanmarkeralphas = { 0.5, 2, 0.5 } })
  end)
  assert_error("one entry per sample", function()
    box_fig({ meanmarkerangles = { 0 } })
  end)
  assert_error("meanmarkerangle must be a number", function()
    box_fig({ meanmarkerangle = "x" })
  end)
end)
