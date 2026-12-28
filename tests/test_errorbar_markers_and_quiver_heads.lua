local plt = require("luaplotlib")

test("errorbar and polar_errorbar accept per-point marker arrays", function()
  local err = plt.figure()
  err:errorbar({ 1, 2 }, { 2, 3 }, { 0.2, 0.3 }, {
    markers = { "square", "diamond" }, markersizes = { 3, 5 },
    markerfacecolors = { "#ff0000", "#0000ff" },
  })
  local esvg = err:to_svg()
  assert_match(esvg, '<rect class="marker"[^>]*fill="#ff0000"')
  assert_match(esvg, '<polygon class="marker"[^>]*fill="#0000ff"')
  assert_equal(err:to_scene().series[1].style.markers[2], "diamond")
  assert_error("must match the number of points", function()
    plt.figure():errorbar({1,2},{1,2},{0.1,0.1},{ markers = { "circle" } })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_errorbar({ 0, 1 }, { 2, 3 }, { 0.2, 0.3 }, {
    markers = { "square", "diamond" }, markersize = { 3, 5 },
    markerfacecolors = { "#ff0000", "#0000ff" },
  })
  local psvg = polar:to_svg()
  assert_match(psvg, '<rect class="marker"[^>]*fill="#ff0000"')
  assert_match(psvg, '<polygon class="marker"[^>]*fill="#0000ff"')
  assert_equal(polar:to_scene().polar.series[1].style.markers[2], "diamond")
  assert_error("must match the number of points", function()
    plt.figure():polar_errorbar({0,1},{1,2},{0.1,0.1},
      { markers = { "circle" } })
  end)
end)

test("quiver and polar_quiver accept plural head/headalpha aliases", function()
  local quiver = plt.figure()
  quiver:quiver({ 0, 1 }, { 0, 1 }, { 1, 1 }, { 1, -1 }, {
    heads = { 4, 8 }, headalphas = { 0.3, 0.7 },
    headcolor = "#ff0000",
  })
  local qsvg = quiver:to_svg()
  assert_match(qsvg, 'class="quiver%-head"[^>]*fill%-opacity="0.3"')
  assert_match(qsvg, 'class="quiver%-head"[^>]*fill%-opacity="0.7"')
  local qstyle = quiver:to_scene().series[1].style
  assert_equal(qstyle.heads[2], 8)
  assert_equal(qstyle.headalphas[2], 0.7)
  assert_error("must match the number of vectors", function()
    plt.figure():quiver({0,1},{0,1},{1,1},{1,1},{ heads = { 4 } })
  end)
  assert_error("must match the number of vectors", function()
    plt.figure():quiver({0,1},{0,1},{1,1},{1,1},{ headalphas = { 0.5 } })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_quiver({ 0, 1 }, { 2, 3 }, { 1, 0 }, { 0, 1 }, {
    heads = { 4, 8 }, headalphas = { 0.3, 0.7 },
    headcolor = "#ff0000",
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="polar%-quiver%-head"[^>]*fill%-opacity="0.3"')
  assert_match(psvg, 'class="polar%-quiver%-head"[^>]*fill%-opacity="0.7"')
  local pstyle = polar:to_scene().polar.series[1].style
  assert_equal(pstyle.heads[2], 8)
  assert_equal(pstyle.headalphas[2], 0.7)
  assert_error("must match the number of vectors", function()
    plt.figure():polar_quiver({0,1},{1,2},{1,1},{1,1},{ heads = { 4 } })
  end)
  assert_error("must match the number of vectors", function()
    plt.figure():polar_quiver({0,1},{1,2},{1,1},{1,1},{ headalphas = { 0.5 } })
  end)
end)
