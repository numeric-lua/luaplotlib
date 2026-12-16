local plt = require("luaplotlib")

local function quiver_fig(opts, polar)
  local fig = plt.figure({ width = 480, height = 480 })
  local options = {
    shaftcolor = "#ff0000", headcolor = "#00ff00",
    headedgecolor = "#0000ff", headedgewidth = 2,
    shaftalpha = 0.4, headalpha = 0.6,
  }
  for key, value in pairs(opts or {}) do options[key] = value end
  if polar then
    fig:polar_quiver({ 0, 1, 2 }, { 2, 3, 4 }, { 1, 1, 1 }, { 1, 1, 1 }, options)
  else
    fig:quiver({ 1, 2, 3 }, { 1, 2, 3 }, { 1, 1, 1 }, { 1, 1, 1 }, options)
  end
  return fig
end

local function check(fig, polar)
  local svg = fig:to_svg()
  local prefix = polar and "polar%-quiver" or "quiver"
  assert_match(svg, 'class="' .. prefix .. '%-shaft"[^>]*stroke="#ff0000"[^>]*stroke%-opacity="0.4"')
  assert_match(svg, 'class="' .. prefix .. '%-head"[^>]*fill="#00ff00"[^>]*fill%-opacity="0.6" stroke="#0000ff" stroke%-width="2" stroke%-opacity="0.6"')
  local scene = fig:to_scene()
  local style = polar and scene.polar.series[1].style or scene.series[1].style
  assert_equal(style.shaftcolor, "#ff0000")
  assert_equal(style.headcolor, "#00ff00")
  assert_equal(style.headedgecolor, "#0000ff")
  assert_equal(style.shaftalpha, 0.4)
  assert_equal(style.headalpha, 0.6)
end

test("Cartesian quiver accepts scalar shaft/head style fallbacks", function()
  local fig = quiver_fig()
  check(fig, false)
  assert_error("must be a #RGB", function()
    quiver_fig({ shaftcolor = "123" })
  end)
  assert_error("must be a #RGB", function()
    quiver_fig({ headcolor = "123" })
  end)
  assert_error("must be a #RGB", function()
    quiver_fig({ headedgecolor = "123" })
  end)
  assert_error("must be <= 1", function()
    quiver_fig({ shaftalpha = 2 })
  end)
  assert_error("must be <= 1", function()
    quiver_fig({ headalpha = 2 })
  end)
end)

test("polar quiver accepts scalar shaft/head style fallbacks", function()
  local fig = quiver_fig(nil, true)
  check(fig, true)
end)
