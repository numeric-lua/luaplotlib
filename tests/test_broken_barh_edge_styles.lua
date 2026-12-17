local plt = require("luaplotlib")

local function broken_fig(opts)
  local fig = plt.figure()
  local options = { edgecolor = "#000000" }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:broken_barh({ { 1, 2 }, { 4, 1.5 } }, { 0, 1 }, options)
  return fig
end

test("broken_barh accepts scalar and per-range outline styles", function()
  local fig = broken_fig({
    edgecolors = { "#ff0000", "#0000ff" },
    edgealpha = 0.5, edgealphas = { 0.7, 0.3 },
    linestyle = "dashed", linejoin = "round", corner = 4, linewidth = 2,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="broken%-barh"[^>]*rx="4"[^>]*stroke="#ff0000" stroke%-width="2" stroke%-opacity="0.7" stroke%-linejoin="round" stroke%-dasharray="6 4"')
  assert_match(svg, 'class="broken%-barh"[^>]*rx="4"[^>]*stroke="#0000ff" stroke%-width="2" stroke%-opacity="0.3" stroke%-linejoin="round" stroke%-dasharray="6 4"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.edgecolors[2], "#0000ff")
  assert_equal(style.edgealpha, 0.5)
  assert_equal(style.edgealphas[1], 0.7)
  assert_equal(style.linestyle, "dashed")
  assert_equal(style.linejoin, "round")
  assert_equal(style.corner, 4)
  assert_error("must have one entry per range", function()
    broken_fig({ edgecolors = { "#ffffff" } })
  end)
  assert_error("must be <= 1", function()
    broken_fig({ edgealpha = 2 })
  end)
  assert_error("must have one entry per range", function()
    broken_fig({ edgealphas = { 0.5 } })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    broken_fig({ linestyle = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    broken_fig({ linejoin = "bad" })
  end)
  assert_error("must be >= 0", function()
    broken_fig({ corner = -1 })
  end)
end)

test("broken_barh scalar edge alpha and linestyle are fallbacks", function()
  local fig = broken_fig({ linestyle = "dotted", edgealpha = 0.6,
    linewidth = 1.5 })
  local svg = fig:to_svg()
  assert_match(svg, 'class="broken%-barh"[^>]*stroke="#000000" stroke%-width="1.5" stroke%-opacity="0.6" stroke%-dasharray="2 3"')
end)
