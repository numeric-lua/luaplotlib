local plt = require("luaplotlib")

local function pie_fig(opts)
  local fig = plt.figure()
  local options = { autopct = true }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:pie({ 2, 3, 5 }, options)
  return fig
end

test("pie percentages accept styled background boxes", function()
  local fig = pie_fig({
    pctbackgroundcolor = "#fff7ed", pctbackgroundalpha = 0.8,
    pctbackgroundpad = 4, pctbackgroundcorner = 5,
    pctbackgroundedgecolor = "#c2410c", pctbackgroundedgewidth = 2,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="pie%-percent%-background"[^>]*rx="5" fill="#fff7ed" fill%-opacity="0.8" stroke="#c2410c" stroke%-width="2"')
  local pie = fig:to_scene().pie
  assert_equal(pie.pctbackgroundcolor, "#fff7ed")
  assert_equal(pie.pctbackgroundalpha, 0.8)
  assert_equal(pie.pctbackgroundpad, 4)
  assert_equal(pie.pctbackgroundcorner, 5)
  assert_equal(pie.pctbackgroundedgecolor, "#c2410c")
  assert_equal(pie.pctbackgroundedgewidth, 2)
  assert_error("pctbackgroundcolor must be a", function()
    pie_fig({ pctbackgroundcolor = "123" })
  end)
  assert_error("must be <= 1", function()
    pie_fig({ pctbackgroundalpha = 2 })
  end)
  assert_error("must be >= 0", function()
    pie_fig({ pctbackgroundpad = -1 })
  end)
  assert_error("must be >= 0", function()
    pie_fig({ pctbackgroundcorner = -1 })
  end)
  assert_error("pctbackgroundedgecolor must be a", function()
    pie_fig({ pctbackgroundedgecolor = "123" })
  end)
  assert_error("must be >= 0", function()
    pie_fig({ pctbackgroundedgewidth = -1 })
  end)
end)
