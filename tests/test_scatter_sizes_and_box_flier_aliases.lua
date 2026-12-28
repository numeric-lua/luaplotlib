local plt = require("luaplotlib")

test("scatter, polar_scatter, and boxplot accept plural alias arrays", function()
  local scatter = plt.figure()
  scatter:scatter({ 1, 2 }, { 2, 3 }, {
    marker = "circle", sizes = { 3, 5 },
  })
  local ssvg = scatter:to_svg()
  assert_match(ssvg, 'class="point"[^>]*r="3"')
  assert_match(ssvg, 'class="point"[^>]*r="5"')
  assert_error("must match the number of points", function()
    plt.figure():scatter({1,2},{1,2},{ sizes = { 3 } })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_scatter({ 0, 1 }, { 2, 3 }, {
    marker = "circle", sizes = { 3, 5 },
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="point"[^>]*r="3"')
  assert_match(psvg, 'class="point"[^>]*r="5"')
  assert_error("must match the number of points", function()
    plt.figure():polar_scatter({0,1},{1,2},{ sizes = { 3 } })
  end)

  local box = plt.figure()
  box:boxplot({ { 1, 2, 3, 100 }, { 2, 3, 4, 200 } }, {
    flier_markers = { "square", "diamond" },
    flier_colors = { "#ff0000", "#0000ff" },
  })
  local bsvg = box:to_svg()
  assert_match(bsvg, '<rect class="box%-outlier"[^>]*fill="#ff0000"')
  assert_match(bsvg, '<polygon class="box%-outlier"[^>]*fill="#0000ff"')
  assert_error("must match the number of samples", function()
    plt.figure():boxplot({ {1,2}, {1,2} }, { flier_markers = { "circle" } })
  end)
  assert_error("must match the number of samples", function()
    plt.figure():boxplot({ {1,2}, {1,2} }, { flier_colors = { "#fff" } })
  end)
end)

test("pie accepts plural leader visibility arrays", function()
  local fig = plt.figure()
  fig:pie({ 1, 2, 3 }, {
    labels = { "a", "b", "c" },
    leader_visibles = { true, false, true },
  })
  local pie = fig:to_scene().pie
  assert_equal(pie.leader_visibles[2], false)
  assert_error("must have one entry per slice", function()
    plt.figure():pie({ 1, 2 }, { leader_visibles = { true } })
  end)
end)
