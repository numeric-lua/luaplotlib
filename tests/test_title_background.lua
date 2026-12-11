local plt = require("luaplotlib")

local function titled_fig(kind, opts)
  local fig
  if kind == "polar" then
    fig = plt.figure({ width = 480, height = 480 })
    fig:polar({ 0, 1 }, { 2, 3 })
  elseif kind == "pie" then
    fig = plt.figure()
    fig:pie({ 1, 2, 3 })
  else
    fig = plt.figure()
    fig:scatter({ 1, 2 }, { 2, 3 })
  end
  local options = { backgroundcolor = "#fff7ed", backgroundalpha = 0.8,
    backgroundpad = 4, backgroundcorner = 5,
    backgroundedgecolor = "#c2410c", backgroundedgewidth = 2 }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:title("Series overview", options)
  return fig
end

test("figure titles accept a styled background box", function()
  local fig = titled_fig("cartesian")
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
    titled_fig("cartesian", { backgroundcolor = "123" })
  end)
  assert_error("must be <= 1", function()
    titled_fig("cartesian", { backgroundalpha = 2 })
  end)
  assert_error("must be >= 0", function()
    titled_fig("cartesian", { backgroundpad = -1 })
  end)
  assert_error("must be >= 0", function()
    titled_fig("cartesian", { backgroundcorner = -1 })
  end)
  assert_error("backgroundedgecolor must be a", function()
    titled_fig("cartesian", { backgroundedgecolor = "123" })
  end)
  assert_error("must be >= 0", function()
    titled_fig("cartesian", { backgroundedgewidth = -1 })
  end)
end)

test("polar and pie titles share the background options", function()
  local polar = titled_fig("polar", { backgroundcolor = "#ecfdf5",
    backgroundcorner = 4, backgroundedgecolor = "#047857" })
  assert_match(polar:to_svg(), 'class="title%-background"[^>]*rx="4" fill="#ecfdf5"')
  assert_equal(polar:to_scene().title_backgroundcolor, "#ecfdf5")
  local pie = titled_fig("pie", { backgroundcolor = "#eff6ff",
    backgroundcorner = 6 })
  assert_match(pie:to_svg(), 'class="title%-background"[^>]*rx="6" fill="#eff6ff"')
  assert_equal(pie:to_scene().title_backgroundcorner, 6)
end)
