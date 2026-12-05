local plt = require("luaplotlib")

local function bar_fig(opts)
  local fig = plt.figure()
  fig:bar({ 1, 2, 3 }, { 2, 4, 3 }, opts or {})
  return fig
end

test("bar value labels accept rotation and background", function()
  local fig = bar_fig({
    show_values = true,
    valuerotation = -15,
    valuebackgroundcolor = "#fef3c7",
    valuebackgroundalpha = 0.6,
    valuebackgroundpad = 5,
    valuebackgroundcorner = 8,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="bar%-value"[^>]*transform="rotate%([%-]15 ')
  assert_match(svg, 'class="bar%-value%-background"[^>]*rx="8" fill="#fef3c7" fill%-opacity="0.6"')
  assert_equal(select(2, svg:gsub('class="bar%-value%-background"', "")), 3)
  local series = fig:to_scene().series[1]
  assert_equal(series.valuerotation, -15)
  assert_equal(series.valuebackgroundcolor, "#fef3c7")
  assert_equal(series.valuebackgroundalpha, 0.6)
  assert_equal(series.valuebackgroundpad, 5)
  assert_equal(series.valuebackgroundcorner, 8)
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

test("barh value labels share background and rotation controls", function()
  local fig = plt.figure()
  fig:barh({ "a", "b" }, { 2, 4 }, {
    show_values = true,
    valuerotation = 10,
    valuebackgroundcolor = "#dbeafe",
    valuebackgroundalpha = 0.75,
    valuebackgroundpad = 4,
    valuebackgroundcorner = 6,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="barh%-value"[^>]*transform="rotate%([%-]?10 ')
  assert_match(svg, 'class="barh%-value%-background"[^>]*rx="6" fill="#dbeafe"')
  assert_equal(select(2, svg:gsub('class="barh%-value%-background"', "")), 2)
  local series = fig:to_scene().series[1]
  assert_equal(series.valuebackgroundpad, 4)
  assert_equal(series.valuebackgroundcorner, 6)
end)
