local plt = require("luaplotlib")

local function title_fig(opts)
  local fig = plt.figure3d()
  fig:plot({ 0, 1 }, { 0, 1 }, { 0, 1 })
  local options = {
    backgroundcolor = "#fff7ed", backgroundalpha = 0.8,
    backgroundpad = 4, backgroundcorner = 5,
    backgroundedgecolor = "#c2410c", backgroundedgewidth = 2,
  }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:title("3-D overview", options)
  return fig
end

test("3-D titles accept styled background boxes", function()
  local fig = title_fig()
  local svg = fig:to_svg()
  assert_match(svg, 'class="title%-background"[^>]*rx="5" fill="#fff7ed" fill%-opacity="0.8" stroke="#c2410c" stroke%-width="2"')
  local scene = fig:to_scene()
  assert_equal(scene.title_backgroundcolor, "#fff7ed")
  assert_equal(scene.title_backgroundalpha, 0.8)
  assert_equal(scene.title_backgroundpad, 4)
  assert_equal(scene.title_backgroundcorner, 5)
  assert_equal(scene.title_backgroundedgecolor, "#c2410c")
  assert_equal(scene.title_backgroundedgewidth, 2)
  assert_error("backgroundcolor must be a", function()
    title_fig({ backgroundcolor = "123" })
  end)
  assert_error("must be <= 1", function()
    title_fig({ backgroundalpha = 2 })
  end)
  assert_error("must be >= 0", function()
    title_fig({ backgroundpad = -1 })
  end)
  assert_error("must be >= 0", function()
    title_fig({ backgroundcorner = -1 })
  end)
  assert_error("backgroundedgecolor must be a", function()
    title_fig({ backgroundedgecolor = "123" })
  end)
  assert_error("must be >= 0", function()
    title_fig({ backgroundedgewidth = -1 })
  end)
end)
