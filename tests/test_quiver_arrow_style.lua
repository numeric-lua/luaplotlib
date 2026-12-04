local plt = require("luaplotlib")

local function quiver_fig(opts)
  local fig = plt.figure()
  fig:quiver({ 1, 2, 3 }, { 1, 2, 3 }, { 1, 2, 1 }, { 1, 0, -1 },
    opts or {})
  return fig
end

local function tags(fig, class)
  local out = {}
  for tag in fig:to_svg():gmatch('<[^>]*class="' .. class .. '"[^>]*/>') do
    out[#out + 1] = tag
  end
  return out
end

test("quiver accepts shaft and head colors", function()
  local fig = quiver_fig({
    shaftcolors = { "#ff0000", "#00ff00", "#0000ff" },
    headcolors = { "#111111", "#222222", "#333333" },
  })
  local shafts, heads = tags(fig, "quiver%-shaft"), tags(fig, "quiver%-head")
  assert_contains(shafts[1], 'stroke="#ff0000"')
  assert_contains(shafts[3], 'stroke="#0000ff"')
  assert_contains(heads[1], 'fill="#111111"')
  assert_contains(heads[2], 'fill="#222222"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.shaftcolors[2], "#00ff00")
  assert_equal(style.headcolors[3], "#333333")
  assert_error("match the number of vectors", function()
    quiver_fig({ shaftcolors = { "#ff0000" } })
  end)
  assert_error("must be a", function()
    quiver_fig({ headcolors = { "#111111", "123", "#333333" } })
  end)
end)

test("quiver accepts head outlines and width", function()
  local fig = quiver_fig({
    headedgecolors = { "#0000ff", "#ff00ff", "#00ffff" },
    headedgewidth = { 1, 2, 3 },
  })
  local heads = tags(fig, "quiver%-head")
  assert_contains(heads[1], 'stroke="#0000ff" stroke-width="1"')
  assert_contains(heads[3], 'stroke="#00ffff" stroke-width="3"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.headedgecolors[2], "#ff00ff")
  assert_equal(style.headedgewidths[3], 3)
  assert_error("match the number of vectors", function()
    quiver_fig({ headedgecolors = { "#0000ff" } })
  end)
  assert_error("must be >= 0", function()
    quiver_fig({ headedgewidth = -1 })
  end)
end)

test("quiver accepts shaft cap styles", function()
  local fig = quiver_fig({ capstyle = "square" })
  assert_match(fig:to_svg(), 'class="quiver%-shaft"[^>]*stroke%-linecap="square"')
  assert_equal(fig:to_scene().series[1].style.capstyle, "square")
  assert_error("must be round", function()
    quiver_fig({ capstyle = "flat" })
  end)
end)
