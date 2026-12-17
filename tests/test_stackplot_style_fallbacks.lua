local plt = require("luaplotlib")

local function stack_fig(opts)
  local fig = plt.figure()
  fig:stackplot({ 1, 2, 3 }, { { 1, 2, 1 }, { 2, 1, 2 } }, opts or {})
  return fig
end

test("stackplot accepts scalar style fallbacks and per-layer edge alpha", function()
  local fig = stack_fig({
    colors = { "#fef3c7", "#bfdbfe" },
    hatch = "+", linewidth = 3, linestyle = "dashed",
    edgealpha = 0.5, edgealphas = { 0.7, 0.3 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="fill%-between"[^>]*fill="url%(#hatch%-2b%-fef3c7%)"[^>]*stroke%-width="3"[^>]*stroke%-dasharray="6 4" stroke%-opacity="0.7"')
  assert_match(svg, 'class="fill%-between"[^>]*fill="url%(#hatch%-2b%-bfdbfe%)"[^>]*stroke%-width="3"[^>]*stroke%-opacity="0.3"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.hatch, "+")
  assert_equal(scene.series[1].style.linewidth, 3)
  assert_equal(scene.series[1].style.linestyle, "dashed")
  assert_equal(scene.series[1].style.edgealpha, 0.7)
  assert_equal(scene.series[2].style.edgealpha, 0.3)
  assert_error("must be /", function()
    stack_fig({ hatch = "bad" })
  end)
  assert_error("must be >= 0", function()
    stack_fig({ linewidth = -1 })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    stack_fig({ linestyle = "bad" })
  end)
  assert_error("must be <= 1", function()
    stack_fig({ edgealpha = 2 })
  end)
  assert_error("must match the number of series", function()
    stack_fig({ edgealphas = { 0.5 } })
  end)
  assert_error("must be <= 1", function()
    stack_fig({ edgealphas = { 0.5, 2 } })
  end)
end)

test("stackplot scalar hatch and linewidth apply when per-layer arrays are absent", function()
  local fig = stack_fig({ hatch = "x", linewidth = 2, linestyle = "dotted",
    edgealpha = 0.6 })
  local svg = fig:to_svg()
  assert_match(svg, 'class="fill%-between"[^>]*fill="url%(#hatch%-78%-[^)]*%)"[^>]*stroke%-width="2"[^>]*stroke%-opacity="0.6"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.linewidth, 2)
  assert_equal(scene.series[1].style.linestyle, "dotted")
  assert_equal(scene.series[1].style.edgealpha, 0.6)
end)
