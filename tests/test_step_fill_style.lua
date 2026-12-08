local plt = require("luaplotlib")

local function step_fig(opts)
  local fig = plt.figure()
  local options = { fill = true }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:step({ 1, 2, 3, 4 }, { 1, 3, 2, 4 }, options)
  return fig
end

test("step fill accepts color, hatch, and boundary styles", function()
  local fig = step_fig({
    fillcolor = "#ff0000", fillhatch = "/", fillalpha = 0.4,
    filledgecolor = "#0000ff", filledgewidth = 2,
    filllinestyle = "dashed",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="step%-fill"[^>]*fill="url%(#hatch%-[^)]*%)')
  assert_match(svg, 'class="step%-fill"[^>]*fill%-opacity="0.4"')
  assert_match(svg, 'class="step%-fill"[^>]*stroke="#0000ff" stroke%-width="2" stroke%-dasharray="6 4"')
  assert_contains(svg, '<pattern id="hatch-')
  local scene = fig:to_scene().series[1]
  assert_equal(scene.fillcolor, "#ff0000")
  assert_equal(scene.fillhatch, "/")
  assert_equal(scene.filledgecolor, "#0000ff")
  assert_equal(scene.filledgewidth, 2)
  assert_equal(scene.filllinestyle, "dashed")
  assert_error("fillcolor must be a", function()
    step_fig({ fillcolor = "123" })
  end)
  assert_error("fillhatch must be", function()
    step_fig({ fillhatch = "q" })
  end)
  assert_error("filledgecolor must be a", function()
    step_fig({ filledgecolor = "123" })
  end)
  assert_error("filledgewidth must be >= 0", function()
    step_fig({ filledgewidth = -1 })
  end)
  assert_error("must be solid", function()
    step_fig({ filllinestyle = "wavy" })
  end)
end)
