local plt = require("luaplotlib")

test("plot, errorbar, and their polar siblings accept marker hatches", function()
  local plot = plt.figure()
  plot:plot({ 1, 2 }, { 2, 3 }, {
    marker = "circle", markerhatch = "/",
  })
  local psvg = plot:to_svg()
  assert_match(psvg, 'class="marker"[^>]*fill="url%(#hatch%-2f%-')
  assert_match(psvg, '<pattern id="hatch%-2f%-')
  assert_equal(plot:to_scene().series[1].style.markerhatch, "/")
  plot = plt.figure()
  plot:plot({ 1, 2 }, { 2, 3 }, {
    marker = "square", markerhatches = { "|", "-" },
  })
  psvg = plot:to_svg()
  assert_match(psvg, 'class="marker"[^>]*fill="url%(#hatch%-7c%-')
  assert_match(psvg, 'class="marker"[^>]*fill="url%(#hatch%-2d%-')
  assert_error("must match the number of points", function()
    plt.figure():plot({1,2},{1,2},{ marker = true, markerhatches = { "/" } })
  end)
  assert_error("must be /", function()
    plt.figure():plot({1,2},{1,2},{ marker = true, markerhatch = "?" })
  end)

  local err = plt.figure()
  err:errorbar({ 1, 2 }, { 2, 3 }, { 0.2, 0.3 }, {
    marker = "circle", markerhatch = ".",
  })
  local esvg = err:to_svg()
  assert_match(esvg, 'class="marker"[^>]*fill="url%(#hatch%-2e%-')
  assert_equal(err:to_scene().series[1].style.markerhatch, ".")
  err = plt.figure()
  err:errorbar({ 1, 2 }, { 2, 3 }, { 0.2, 0.3 }, {
    marker = "square", markerhatches = { "o", "x" },
  })
  esvg = err:to_svg()
  assert_match(esvg, 'class="marker"[^>]*fill="url%(#hatch%-6f%-')
  assert_match(esvg, 'class="marker"[^>]*fill="url%(#hatch%-78%-')
  assert_error("must match the number of points", function()
    plt.figure():errorbar({1,2},{1,2},{0.1,0.1},{ markerhatches = { "/" } })
  end)
  assert_error("must be /", function()
    plt.figure():errorbar({1,2},{1,2},{0.1,0.1},{ markerhatch = "?" })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar({ 0, 1 }, { 2, 3 }, { marker = "circle", markerhatch = "+" })
  local plsvg = polar:to_svg()
  assert_match(plsvg, 'class="marker"[^>]*fill="url%(#polar%-hatch%-2b%-')
  assert_error("must be /", function()
    plt.figure():polar({0,1},{1,2},{ marker = true, markerhatch = "?" })
  end)

  local perr = plt.figure({ width = 480, height = 480 })
  perr:polar_errorbar({ 0, 1 }, { 2, 3 }, { 0.2, 0.3 }, {
    marker = "circle", markerhatch = ".",
  })
  local pesvg = perr:to_svg()
  assert_match(pesvg, 'class="marker"[^>]*fill="url%(#polar%-hatch%-2e%-')
  assert_error("must be /", function()
    plt.figure():polar_errorbar({0,1},{1,2},{0.1,0.1},
      { marker = true, markerhatch = "?" })
  end)
end)

test("scatter3 accepts hatches per point", function()
  local s3 = plt.figure3d({ width = 480, height = 360 })
  s3:scatter({ 1, 2 }, { 1, 2 }, { 1, 2 }, {
    hatches = { "|", "+" },
    colors = { "#ff0000", "#0000ff" },
  })
  local svg = s3:to_svg()
  assert_match(svg, 'class="scatter3d%-marker"[^>]*fill="url%(#hatch3d%-7c%-')
  assert_match(svg, 'class="scatter3d%-marker"[^>]*fill="url%(#hatch3d%-2b%-')
  assert_equal(s3:to_scene().series[1].hatches[2], "+")
  assert_error("must have one entry per point", function()
    plt.figure3d():scatter({1,2},{1,2},{1,2},{ hatches = { "|" } })
  end)
  assert_error("must be /", function()
    plt.figure3d():scatter({1,2},{1,2},{1,2},{ hatches = { "|", "?" } })
  end)
end)
