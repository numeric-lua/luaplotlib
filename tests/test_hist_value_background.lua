local plt = require("luaplotlib")

local function hist_fig(opts)
  local fig = plt.figure()
  local options = {
    bins = { 1, 2, 3, 4, 5, 6 }, histtype = "bar", show_values = true,
  }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:hist({ 1, 1, 2, 3, 4, 5 }, options)
  return fig
end

test("hist value labels accept rotation and background boxes", function()
  local fig = hist_fig({
    valuerotation = -12, valuebackgroundcolor = "#f8fafc",
    valuebackgroundalpha = 0.9, valuebackgroundpad = 4,
    valuebackgroundcorner = 5,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="hist%-value"[^>]*transform="rotate%([%-]12 ')
  assert_match(svg, 'class="hist%-value%-background"[^>]*rx="5" fill="#f8fafc" fill%-opacity="0.9"')
  assert_match(svg, 'class="hist%-value%-background"[^>]*transform="rotate%([%-]12 ')
  local series = fig:to_scene().series[1]
  assert_equal(series.valuerotation, -12)
  assert_equal(series.valuebackgroundcolor, "#f8fafc")
  assert_equal(series.valuebackgroundalpha, 0.9)
  assert_equal(series.valuebackgroundpad, 4)
  assert_equal(series.valuebackgroundcorner, 5)
  assert_error("valuerotation must be a number", function()
    hist_fig({ valuerotation = "x" })
  end)
  assert_error("valuebackgroundcolor must be a", function()
    hist_fig({ valuebackgroundcolor = "123" })
  end)
  assert_error("valuebackgroundalpha must be <= 1", function()
    hist_fig({ valuebackgroundalpha = 2 })
  end)
  assert_error("valuebackgroundpad must be >= 0", function()
    hist_fig({ valuebackgroundpad = -1 })
  end)
  assert_error("valuebackgroundcorner must be >= 0", function()
    hist_fig({ valuebackgroundcorner = -1 })
  end)
end)
