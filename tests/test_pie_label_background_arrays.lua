local plt = require("luaplotlib")

local function pie_fig(opts)
  local fig = plt.figure()
  local options = { labels = { "one", "two", "three" } }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:pie({ 2, 3, 5 }, options)
  return fig
end

test("pie label backgrounds accept per-slice arrays", function()
  local fig = pie_fig({
    labelbackgroundcolors = { "#fef3c7", "#e0f2fe", "#ede9fe" },
    labelbackgroundalphas = { 0.3, 0.6, 0.9 },
    labelbackgroundpads = { 1, 2, 3 },
    labelbackgroundcorners = { 1, 3, 5 },
    labelbackgroundedgecolors = { "#b45309", "#1d4ed8", "#6d28d9" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="pie%-label%-background"[^>]*rx="1" fill="#fef3c7" fill%-opacity="0.3" stroke="#b45309"')
  assert_match(svg, 'class="pie%-label%-background"[^>]*rx="5" fill="#ede9fe" fill%-opacity="0.9" stroke="#6d28d9"')
  local pie = fig:to_scene().pie
  assert_equal(pie.labelbackgroundcolors[2], "#e0f2fe")
  assert_equal(pie.labelbackgroundalphas[3], 0.9)
  assert_equal(pie.labelbackgroundpads[3], 3)
  assert_equal(pie.labelbackgroundcorners[2], 3)
  assert_equal(pie.labelbackgroundedgecolors[1], "#b45309")
  assert_error("one entry per slice", function()
    pie_fig({ labelbackgroundcolors = { "#ffffff" } })
  end)
  assert_error("one entry per slice", function()
    pie_fig({ labelbackgroundpads = { 1 } })
  end)
  assert_error("must be <= 1", function()
    pie_fig({ labelbackgroundalphas = { 0.5, 2, 0.5 } })
  end)
  assert_error("must be >= 0", function()
    pie_fig({ labelbackgroundcorners = { 1, -1, 1 } })
  end)
end)
