local plt = require("luaplotlib")

test("axhspan and axvspan accept outline styles", function()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 2, 3 })
  fig:axhspan(2, 3, {
    color = "#fef3c7", alpha = 0.4, hatch = "/",
    edgecolor = "#b45309", edgewidth = 2, edgealpha = 0.6,
    linestyle = "dashed", linejoin = "round",
  })
  fig:axvspan(1, 2, {
    color = "#e0f2fe", alpha = 0.3,
    edgecolor = "#1d4ed8", edgewidth = 3, edgealpha = 0.8,
    linestyle = "dotted", linejoin = "bevel",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="span axhspan"[^>]*stroke="#b45309" stroke%-width="2" stroke%-opacity="0.6" stroke%-linejoin="round" stroke%-dasharray="6 4"')
  assert_match(svg, 'class="span axvspan"[^>]*stroke="#1d4ed8" stroke%-width="3" stroke%-opacity="0.8" stroke%-linejoin="bevel" stroke%-dasharray="2 3"')
  local scene = fig:to_scene()
  local h = scene.series[2].style
  local v = scene.series[3].style
  assert_equal(h.edgecolor, "#b45309")
  assert_equal(h.edgewidth, 2)
  assert_equal(h.edgealpha, 0.6)
  assert_equal(h.linestyle, "dashed")
  assert_equal(h.linejoin, "round")
  assert_equal(v.edgecolor, "#1d4ed8")
  assert_equal(v.linejoin, "bevel")
  assert_error("must be a #RGB", function()
    local f = plt.figure(); f:axhspan(0, 1, { edgecolor = "123" })
  end)
  assert_error("must be >= 0", function()
    local f = plt.figure(); f:axvspan(0, 1, { edgewidth = -1 })
  end)
  assert_error("must be <= 1", function()
    local f = plt.figure(); f:axhspan(0, 1, { edgealpha = 2 })
  end)
  assert_error("linestyle must be solid", function()
    local f = plt.figure(); f:axhspan(0, 1, { linestyle = "bad" })
  end)
  assert_error("linejoin must be miter", function()
    local f = plt.figure(); f:axvspan(0, 1, { linejoin = "bad" })
  end)
end)
