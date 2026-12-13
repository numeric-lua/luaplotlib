local plt = require("luaplotlib")

local function pie_fig(opts)
  local fig = plt.figure()
  local options = { autopct = true }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:pie({ 2, 3, 5 }, options)
  return fig
end

test("pie percentage backgrounds accept per-slice arrays", function()
  local fig = pie_fig({
    pctbackgroundcolors = { "#fef3c7", "#e0f2fe", "#ede9fe" },
    pctbackgroundalphas = { 0.3, 0.6, 0.9 },
    pctbackgroundpads = { 1, 2, 3 },
    pctbackgroundcorners = { 1, 3, 5 },
    pctbackgroundedgecolors = { "#b45309", "#1d4ed8", "#6d28d9" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="pie%-percent%-background"[^>]*rx="1" fill="#fef3c7" fill%-opacity="0.3" stroke="#b45309"')
  assert_match(svg, 'class="pie%-percent%-background"[^>]*rx="5" fill="#ede9fe" fill%-opacity="0.9" stroke="#6d28d9"')
  local pie = fig:to_scene().pie
  assert_equal(pie.pctbackgroundcolors[2], "#e0f2fe")
  assert_equal(pie.pctbackgroundalphas[3], 0.9)
  assert_equal(pie.pctbackgroundpads[3], 3)
  assert_equal(pie.pctbackgroundcorners[2], 3)
  assert_equal(pie.pctbackgroundedgecolors[1], "#b45309")
  assert_error("one entry per slice", function()
    pie_fig({ pctbackgroundcolors = { "#ffffff" } })
  end)
  assert_error("one entry per slice", function()
    pie_fig({ pctbackgroundpads = { 1 } })
  end)
  assert_error("must be <= 1", function()
    pie_fig({ pctbackgroundalphas = { 0.5, 2, 0.5 } })
  end)
  assert_error("must be >= 0", function()
    pie_fig({ pctbackgroundcorners = { 1, -1, 1 } })
  end)
end)
