local plt = require("luaplotlib")

test("hist rwidth/rwidths and norm aliases", function()
  local hist = plt.figure()
  hist:hist({ 1, 2, 3 }, { bins = 2, rwidth = 0.5 })
  local scene = hist:to_scene().series[1]
  assert_equal(scene.rwidth, 0.5)
  assert_error("requires histtype bar", function()
    plt.figure():hist({1,2,3},{ bins=2, histtype="step", rwidth = 0.5 })
  end)
  assert_error("must be positive", function()
    plt.figure():hist({1,2,3},{ bins=2, rwidth = 0 })
  end)

  hist = plt.figure()
  hist:hist({ 1, 2, 3, 4 }, { bins = 3, rwidths = { 0.25, 0.5, 0.75 } })
  scene = hist:to_scene().series[1]
  assert_equal(scene.rwidths[2], 0.5)
  local widths = {}
  for width in hist:to_svg():gmatch('class="hist%-bin"[^>]-width="([^"]+)"') do
    widths[width] = true
  end
  local count = 0
  for _ in pairs(widths) do count = count + 1 end
  assert_true(count >= 2)
  assert_error("must have one entry per bin", function()
    plt.figure():hist({1,2,3},{ bins=2, rwidths = { 0.5 } })
  end)
  assert_error("must be positive", function()
    plt.figure():hist({1,2,3},{ bins=2, rwidths = { 0.5, 0 } })
  end)

  local heat = plt.figure()
  heat:hist2d({ 1, 2, 3, 4 }, { 1, 2, 3, 4 }, {
    bins = 2, norm = "log",
  })
  assert_equal(heat:to_scene().series[1].color_norm, "log")
  assert_error("must be 'linear' or 'log'", function()
    plt.figure():hist2d({1,2},{1,2},{ norm = "bad" })
  end)

  local hex = plt.figure()
  hex:hexbin({ 1, 2, 2, 3 }, { 1, 2, 3, 2 }, {
    gridsize = 3, color_norm = "log",
  })
  assert_equal(hex:to_scene().series[1].norm, "log")
  assert_error("must be 'linear' or 'log'", function()
    plt.figure():hexbin({1,2},{1,2},{ color_norm = "bad" })
  end)
end)

test("scatter and polar_scatter accept markerface aliases", function()
  local scatter = plt.figure()
  scatter:scatter({ 1, 2 }, { 2, 3 }, {
    markerfacecolor = "#ff0000",
  })
  assert_match(scatter:to_svg(), 'class="point"[^>]*fill="#ff0000"')
  scatter = plt.figure()
  scatter:scatter({ 1, 2 }, { 2, 3 }, {
    markerfacecolors = { "#ff0000", "#00ff00" },
  })
  local svg = scatter:to_svg()
  assert_match(svg, 'class="point"[^>]*fill="#ff0000"')
  assert_match(svg, 'class="point"[^>]*fill="#00ff00"')

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_scatter({ 0, 1 }, { 2, 3 }, {
    markerfacecolors = { "#0000ff", "#ffff00" },
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="point"[^>]*fill="#0000ff"')
  assert_match(psvg, 'class="point"[^>]*fill="#ffff00"')
  assert_error("must match the number of points", function()
    plt.figure():scatter({1,2},{1,2},{ markerfacecolors = { "#fff" } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():polar_scatter({0,1},{1,2},{ markerfacecolors = { "#fff" } })
  end)
end)
