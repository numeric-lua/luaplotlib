local plt = require("luaplotlib")

local function bar_fig(opts)
  local fig = plt.figure({ width = 480, height = 480 })
  local options = { show_values = true }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:polar_bar({ 0, 1 }, { 2, 3 }, options)
  return fig
end

test("polar bar values accept rotation and background boxes", function()
  local fig = bar_fig({
    valuerotation = -12,
    valuebackgroundcolor = "#f8fafc",
    valuebackgroundalpha = 0.9,
    valuebackgroundpad = 4,
    valuebackgroundcorner = 5,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-bar%-value"[^>]*transform="rotate%([%-]12 ')
  assert_match(svg, 'class="polar%-bar%-value%-background"[^>]*rx="5" fill="#f8fafc" fill%-opacity="0.9"')
  assert_match(svg, 'class="polar%-bar%-value%-background"[^>]*transform="rotate%([%-]12 ')
  local style = fig:to_scene().polar.series[1]
  assert_equal(style.valuerotation, -12)
  assert_equal(style.valuebackgroundcolor, "#f8fafc")
  assert_equal(style.valuebackgroundalpha, 0.9)
  assert_equal(style.valuebackgroundpad, 4)
  assert_equal(style.valuebackgroundcorner, 5)
  assert_error("valuerotation must be a number", function()
    bar_fig({ valuerotation = "x" })
  end)
  assert_error("valuebackgroundcolor must be a", function()
    bar_fig({ valuebackgroundcolor = "123" })
  end)
  assert_error("valuebackgroundalpha must be <= 1", function()
    bar_fig({ valuebackgroundalpha = 2 })
  end)
  assert_error("valuebackgroundpad must be >= 0", function()
    bar_fig({ valuebackgroundpad = -1 })
  end)
  assert_error("valuebackgroundcorner must be >= 0", function()
    bar_fig({ valuebackgroundcorner = -1 })
  end)
end)
