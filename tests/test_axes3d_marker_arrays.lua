local plt = require("luaplotlib")

test("3-D line markers accept per-point face colors and alphas", function()
  local fig = plt.figure3d()
  fig:plot({ 0, 1, 2 }, { 0, 1, 0 }, { 0, 1, 2 }, {
    marker = "circle", markersize = 5,
    markerfacecolors = { "#ff0000", "#00ff00", "#0000ff" },
    markerfillalphas = { 0.2, 0.4, 0.6 },
    markeralpha = 0.7, markeralphas = { 0.3, 0.5, 0.7 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="line3d%-marker"[^>]*fill="#ff0000" fill%-opacity="0.2"')
  assert_match(svg, 'class="line3d%-marker"[^>]*fill="#0000ff" fill%-opacity="0.6"')
  local series = fig:to_scene().series[1]
  assert_equal(series.markerfacecolors[2], "#00ff00")
  assert_equal(series.markerfillalphas[3], 0.6)
  assert_equal(series.markeralpha, 0.7)
  assert_equal(series.markeralphas[2], 0.5)
  assert_error("must have one entry per point", function()
    local f = plt.figure3d(); f:plot({0,1},{0,1},{0,1}, {
      markerfacecolors = { "#ffffff" } })
  end)
  assert_error("must have one entry per point", function()
    local f = plt.figure3d(); f:plot({0,1},{0,1},{0,1}, {
      markerfillalphas = { 0.5 } })
  end)
  assert_error("must be <= 1", function()
    local f = plt.figure3d(); f:plot({0,1},{0,1},{0,1}, {
      markeralpha = 2 })
  end)
  assert_error("must be a #RGB", function()
    local f = plt.figure3d(); f:plot({0,1},{0,1},{0,1}, {
      markerfacecolors = { "#ffffff", "123" } })
  end)
end)

test("3-D scatter accepts per-point marker face colors", function()
  local fig = plt.figure3d()
  fig:scatter({ 0, 1, 2 }, { 0, 1, 0 }, { 0, 1, 2 }, {
    markersize = 5,
    markerfacecolors = { "#ff0000", "#00ff00", "#0000ff" },
    edgecolor = "#000000",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="scatter3d%-marker"[^>]*fill="#ff0000"')
  assert_match(svg, 'class="scatter3d%-marker"[^>]*fill="#0000ff"')
  local series = fig:to_scene().series[1]
  assert_equal(series.markerfacecolors[2], "#00ff00")
  assert_error("must have one entry per point", function()
    local f = plt.figure3d(); f:scatter({0,1},{0,1},{0,1}, {
      markerfacecolors = { "#ffffff" } })
  end)
  assert_error("must be a #RGB", function()
    local f = plt.figure3d(); f:scatter({0,1},{0,1},{0,1}, {
      markerfacecolors = { "#ffffff", "123" } })
  end)
end)
