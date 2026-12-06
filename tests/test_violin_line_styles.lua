local plt = require("luaplotlib")

local function violin_fig(opts)
  local fig = plt.figure()
  local options = { showmeans = true, meanline = true }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:violinplot({ { 1, 2, 2, 3, 4 }, { 2, 3, 3, 4, 5 } }, options)
  return fig
end

test("violin components accept independent line styles", function()
  local fig = violin_fig({
    medianlinestyle = "dotted", quartilelinestyle = "solid",
    centerlinestyle = "dashed", meanlinestyle = "dotted",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="violin%-median"[^>]*stroke%-dasharray="2 3"')
  assert_match(svg, 'class="violin%-quartile"[^>]*stroke%-width="[^"]*"/>')
  assert_match(svg, 'class="violin%-center"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="violin%-mean%-line"[^>]*stroke%-dasharray="2 3"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.medianlinestyle, "dotted")
  assert_equal(style.quartilelinestyle, "solid")
  assert_equal(style.centerlinestyle, "dashed")
  assert_equal(style.meanlinestyle, "dotted")
  assert_error("must be solid", function()
    violin_fig({ medianlinestyle = "wavy" })
  end)
  assert_error("must be solid", function()
    violin_fig({ meanlinestyle = "wavy" })
  end)
end)

test("violin body opacity is independently configurable", function()
  local fig = violin_fig({ bodyalpha = 0.2 })
  assert_match(fig:to_svg(), 'class="violin%-body"[^>]*fill%-opacity="0.2"')
  assert_equal(fig:to_scene().series[1].style.bodyalpha, 0.2)
  assert_error("bodyalpha must be <= 1", function()
    violin_fig({ bodyalpha = 2 })
  end)
end)
