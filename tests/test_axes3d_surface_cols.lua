local plt = require("luaplotlib")

local function surface_fig(opts)
  local fig = plt.figure3d()
  fig:surface({ 0, 1, 2 }, { 0, 1, 2 }, {
    { 0, 1, 2 }, { 1, 2, 3 }, { 2, 3, 4 },
  }, opts or {})
  return fig
end

local function lines(fig)
  local out = {}
  for tag in fig:to_svg():gmatch('<line x1="[^"]*" y1="[^"]*" x2="[^"]*" y2="[^"]*" stroke="#[0-9a-f]*"[^>]*/>') do
    out[#out + 1] = tag
  end
  return out
end

test("3-D surface accepts per-column wire styles", function()
  local fig = surface_fig({
    showrows = false,
    colcolors = { "#ff0000", "#00ff00", "#0000ff" },
    colwidths = { 1, 2, 3 },
    colalphas = { 0.3, 0.6, 0.9 },
    collinestyles = { "solid", "dashed", "dotted" },
  })
  local tags = lines(fig)
  assert_match(tags[1], 'stroke="#ff0000" stroke%-width="1" stroke%-opacity="0.3"')
  assert_match(tags[3], 'stroke="#00ff00" stroke%-width="2" stroke%-dasharray="6 4"')
  assert_match(tags[5], 'stroke="#0000ff" stroke%-width="3" stroke%-dasharray="2 3"')
  local scene = fig:to_scene().series[1]
  assert_equal(scene.colcolors[2], "#00ff00")
  assert_equal(scene.colwidths[3], 3)
  assert_equal(scene.colalphas[1], 0.3)
  assert_equal(scene.collinestyles[2], "dashed")
  assert_error("one color per column", function()
    surface_fig({ colcolors = { "#ff0000" } })
  end)
  assert_error("non%-negative", function()
    surface_fig({ colwidths = { 1, -1, 1 } })
  end)
  assert_error("must be solid", function()
    surface_fig({ collinestyles = { "solid", "wavy", "solid" } })
  end)
end)

test("3-D surface accepts per-row line styles", function()
  local fig = surface_fig({
    showcols = false,
    wirelinestyles = { "solid", "dashed", "dotted" },
  })
  local tags = lines(fig)
  assert_match(tags[3], 'stroke%-dasharray="6 4"')
  assert_match(tags[5], 'stroke%-dasharray="2 3"')
  assert_equal(fig:to_scene().series[1].wirelinestyles[2], "dashed")
  assert_error("one style per row", function()
    surface_fig({ wirelinestyles = { "solid" } })
  end)
end)
