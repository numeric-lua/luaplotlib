local plt = require("luaplotlib")

local function pie_fig(opts)
  local fig = plt.figure()
  local options = { labels = { "one", "two", "three" } }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:pie({ 2, 3, 5 }, options)
  return fig
end

test("pie labels accept styled background boxes", function()
  local fig = pie_fig({
    labelbackgroundcolor = "#fff7ed", labelbackgroundalpha = 0.8,
    labelbackgroundpad = 4, labelbackgroundcorner = 5,
    labelbackgroundedgecolor = "#c2410c", labelbackgroundedgewidth = 2,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="pie%-label%-background"[^>]*rx="5" fill="#fff7ed" fill%-opacity="0.8" stroke="#c2410c" stroke%-width="2"')
  local pie = fig:to_scene().pie
  assert_equal(pie.labelbackgroundcolor, "#fff7ed")
  assert_equal(pie.labelbackgroundalpha, 0.8)
  assert_equal(pie.labelbackgroundpad, 4)
  assert_equal(pie.labelbackgroundcorner, 5)
  assert_equal(pie.labelbackgroundedgecolor, "#c2410c")
  assert_equal(pie.labelbackgroundedgewidth, 2)
  assert_error("labelbackgroundcolor must be a", function()
    pie_fig({ labelbackgroundcolor = "123" })
  end)
  assert_error("must be <= 1", function()
    pie_fig({ labelbackgroundalpha = 2 })
  end)
  assert_error("must be >= 0", function()
    pie_fig({ labelbackgroundpad = -1 })
  end)
  assert_error("must be >= 0", function()
    pie_fig({ labelbackgroundcorner = -1 })
  end)
  assert_error("labelbackgroundedgecolor must be a", function()
    pie_fig({ labelbackgroundedgecolor = "123" })
  end)
  assert_error("must be >= 0", function()
    pie_fig({ labelbackgroundedgewidth = -1 })
  end)
end)

test("rotated pie labels rotate their background boxes", function()
  local fig = pie_fig({ rotatelabels = true, labelbackgroundcolor = "#f8fafc" })
  assert_match(fig:to_svg(), 'class="pie%-label%-background"[^>]*fill="#f8fafc"[^>]*transform="rotate%(')
end)
