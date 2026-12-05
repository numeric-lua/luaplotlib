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

test("3-D surface accepts row and column visibility", function()
  local both = surface_fig()
  local rows_only = surface_fig({ showcols = false })
  local cols_only = surface_fig({ showrows = false })
  assert_equal(#lines(both), 12)
  assert_equal(#lines(rows_only), 6)
  assert_equal(#lines(cols_only), 6)
  local scene = rows_only:to_scene().series[1]
  assert_equal(scene.showrows, true)
  assert_equal(scene.showcols, false)
  assert_error("showrows must be a boolean", function()
    surface_fig({ showrows = "yes" })
  end)
  assert_error("showcols must be a boolean", function()
    surface_fig({ showcols = "yes" })
  end)
end)

test("3-D surface accepts per-row wire styles", function()
  local fig = surface_fig({
    showcols = false,
    wirecolors = { "#ff0000", "#00ff00", "#0000ff" },
    wirewidths = { 1, 2, 3 },
    wirealphas = { 0.3, 0.6, 0.9 },
  })
  local tags = lines(fig)
  assert_match(tags[1], 'stroke="#ff0000" stroke%-width="1" stroke%-opacity="0.3"')
  assert_match(tags[3], 'stroke="#00ff00" stroke%-width="2" stroke%-opacity="0.6"')
  assert_match(tags[5], 'stroke="#0000ff" stroke%-width="3" stroke%-opacity="0.9"')
  local scene = fig:to_scene().series[1]
  assert_equal(scene.wirecolors[2], "#00ff00")
  assert_equal(scene.wirewidths[3], 3)
  assert_equal(scene.wirealphas[1], 0.3)
  assert_error("one color per row", function()
    surface_fig({ wirecolors = { "#ff0000" } })
  end)
  assert_error("non%-negative", function()
    surface_fig({ wirewidths = { 1, -1, 1 } })
  end)
  assert_error("in %[0, 1%]", function()
    surface_fig({ wirealphas = { 0.5, 2, 0.5 } })
  end)
end)
