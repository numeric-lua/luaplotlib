local plt = require("luaplotlib")

local function bar_fig(opts)
  local fig = plt.figure({ width = 480, height = 480 })
  local options = { show_values = true }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:polar_bar({ 0, 1, 2 }, { 2, 3, 4 }, options)
  return fig
end

test("polar bar value backgrounds accept per-bar arrays", function()
  local fig = bar_fig({
    valuerotations = { -10, 0, 10 },
    valuebackgroundcolors = { "#fef3c7", "#e0f2fe", "#ede9fe" },
    valuebackgroundalphas = { 0.3, 0.5, 0.7 },
    valuebackgroundpads = { 1, 2, 3 },
    valuebackgroundcorners = { 1, 2, 3 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-bar%-value%-background"[^>]*rx="1" fill="#fef3c7" fill%-opacity="0.3"')
  assert_match(svg, 'class="polar%-bar%-value%-background"[^>]*rx="3" fill="#ede9fe" fill%-opacity="0.7"')
  assert_match(svg, 'class="polar%-bar%-value"[^>]*transform="rotate%([%-]10 ')
  assert_match(svg, 'class="polar%-bar%-value"[^>]*transform="rotate%(10 ')
  local style = fig:to_scene().polar.series[1]
  assert_equal(style.valuerotations[1], -10)
  assert_equal(style.valuebackgroundcolors[2], "#e0f2fe")
  assert_equal(style.valuebackgroundalphas[3], 0.7)
  assert_equal(style.valuebackgroundpads[3], 3)
  assert_equal(style.valuebackgroundcorners[3], 3)
  assert_error("one entry per bar", function()
    bar_fig({ valuerotations = { 0 } })
  end)
  assert_error("one entry per bar", function()
    bar_fig({ valuebackgroundcolors = { "#ffffff" } })
  end)
  assert_error("must be <= 1", function()
    bar_fig({ valuebackgroundalphas = { 0.5, 2, 0.5 } })
  end)
  assert_error("must be >= 0", function()
    bar_fig({ valuebackgroundpads = { 1, -1, 2 } })
  end)
  assert_error("must be >= 0", function()
    bar_fig({ valuebackgroundcorners = { 1, 2, -1 } })
  end)
end)
