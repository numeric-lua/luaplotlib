local plt = require("luaplotlib")

test("scatter and polar_scatter accept plural marker arrays", function()
  local fig = plt.figure()
  fig:scatter({ 1, 2, 3 }, { 2, 3, 4 }, {
    markers = { "circle", "square", "diamond" },
    markersizes = { 3, 5, 7 },
    markerangles = { 0, 15, 30 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="point"[^>]*r="3"')
  assert_match(svg, 'width="10" height="10"')
  assert_match(svg, 'rotate%(30 ')
  local scene = fig:to_scene().series[1]
  assert_equal(scene.radii[2], 5)
  assert_equal(scene.style.markers[3], "diamond")
  assert_equal(scene.style.markerangles[2], 15)
  assert_error("must match the number of points", function()
    plt.figure():scatter({1,2},{1,2},{ markersizes = { 3 } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():scatter({1,2},{1,2},{ markers = { "circle" } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():scatter({1,2},{1,2},{ markerangles = { 0 } })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_scatter({ 0, 1, 2 }, { 2, 3, 4 }, {
    markers = { "circle", "square", "diamond" },
    markersizes = { 3, 5, 7 },
    markerangles = { 0, 15, 30 },
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="point"[^>]*r="3"')
  assert_match(psvg, 'width="10" height="10"')
  assert_match(psvg, 'rotate%(30 ')
  local pscene = polar:to_scene().polar.series[1]
  assert_equal(pscene.style.radius, 3)
  assert_equal(pscene.style.markers[3], "diamond")
  assert_equal(pscene.style.markerangles[2], 15)
  assert_error("must match the number of points", function()
    plt.figure():polar_scatter({0,1},{1,2},{ markersizes = { 3 } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():polar_scatter({0,1},{1,2},{ markers = { "circle" } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():polar_scatter({0,1},{1,2},{ markerangles = { 0 } })
  end)
end)
