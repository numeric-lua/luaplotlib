local plt = require("luaplotlib")

local function label_fig(opts)
  local fig = plt.figure()
  fig:scatter({ 1, 2 }, { 2, 3 })
  local options = {
    backgroundcolor = "#fff7ed", backgroundalpha = 0.8,
    backgroundpad = 4, backgroundcorner = 5,
    backgroundedgecolor = "#c2410c", backgroundedgewidth = 2,
  }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:xlabel("horizontal", options)
  fig:ylabel("vertical", options)
  return fig
end

test("axis labels accept styled background boxes", function()
  local fig = label_fig()
  local svg = fig:to_svg()
  assert_match(svg, 'class="xlabel%-background"[^>]*rx="5" fill="#fff7ed" fill%-opacity="0.8" stroke="#c2410c" stroke%-width="2"')
  assert_match(svg, 'class="ylabel%-background"[^>]*rx="5" fill="#fff7ed" fill%-opacity="0.8".*rotate%([%-]90 ')
  local scene = fig:to_scene()
  assert_equal(scene.xlabel_backgroundcolor, "#fff7ed")
  assert_equal(scene.xlabel_backgroundalpha, 0.8)
  assert_equal(scene.xlabel_backgroundpad, 4)
  assert_equal(scene.xlabel_backgroundcorner, 5)
  assert_equal(scene.xlabel_backgroundedgecolor, "#c2410c")
  assert_equal(scene.xlabel_backgroundedgewidth, 2)
  assert_equal(scene.ylabel_backgroundcolor, "#fff7ed")
  assert_equal(scene.ylabel_backgroundcorner, 5)
  assert_error("backgroundcolor must be a", function()
    label_fig({ backgroundcolor = "123" })
  end)
  assert_error("must be <= 1", function()
    label_fig({ backgroundalpha = 2 })
  end)
  assert_error("must be >= 0", function()
    label_fig({ backgroundpad = -1 })
  end)
  assert_error("must be >= 0", function()
    label_fig({ backgroundcorner = -1 })
  end)
  assert_error("backgroundedgecolor must be a", function()
    label_fig({ backgroundedgecolor = "123" })
  end)
  assert_error("must be >= 0", function()
    label_fig({ backgroundedgewidth = -1 })
  end)
end)
