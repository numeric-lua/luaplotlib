local plt = require("luaplotlib")

test("legend marker handles accept edge caps", function()
  local fig = plt.figure()
  fig:scatter({ 1, 2 }, { 2, 3 }, {
    label = "one", marker = "square", edgecolor = "#000000", linewidth = 2,
  })
  fig:scatter({ 1.5, 2.5 }, { 2.5, 3.5 }, {
    label = "two", marker = "diamond", edgecolor = "#000000", linewidth = 2,
  })
  fig:legend({
    handleedgecolor = "#000000", handleedgewidth = 2,
    handleedgecap = "round",
    handleedgecaps = { "round", "square" },
  })
  local svg = fig:to_svg()
  assert_contains(svg,
    'stroke="#000000" stroke-width="2" stroke-linecap="round"')
  assert_contains(svg,
    'stroke="#000000" stroke-width="2" stroke-linecap="square"')
  local legend = fig:to_scene().legend_style
  assert_equal(legend.handleedgecap, "round")
  assert_equal(legend.handleedgecaps[2], "square")
  assert_error("must be round, butt, or square", function()
    plt.figure():legend({ handleedgecap = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    local bad = plt.figure()
    bad:scatter({ 1 }, { 1 }, { label = "x" })
    bad:legend({ handleedgecaps = { "bad" } })
  end)
end)

test("3D plots accept marker size and face color aliases", function()
  local plot = plt.figure3d({ width = 480, height = 360 })
  plot:plot({ 1, 2 }, { 1, 2 }, { 1, 2 }, {
    marker = "square", markersizes = { 3, 6 },
  })
  local psvg = plot:to_svg()
  assert_match(psvg, 'class="line3d%-marker"[^>]*width="6"')
  assert_match(psvg, 'class="line3d%-marker"[^>]*width="12"')
  assert_equal(plot:to_scene().series[1].markersizes[2], 6)
  assert_error("must have one entry per point", function()
    plt.figure3d():plot({1,2},{1,2},{1,2},{ markersizes = { 3 } })
  end)

  local scatter = plt.figure3d({ width = 480, height = 360 })
  scatter:scatter({ 1, 2, 3 }, { 1, 2, 3 }, { 1, 2, 3 }, {
    marker = "circle", markersizes = { 3, 4, 5 },
    markerfacecolor = { "#ff0000", "#00ff00", "#0000ff" },
  })
  local ssvg = scatter:to_svg()
  assert_match(ssvg, 'class="scatter3d%-marker"[^>]*r="3"')
  assert_match(ssvg, 'class="scatter3d%-marker"[^>]*r="5"')
  assert_match(ssvg, 'class="scatter3d%-marker"[^>]*fill="#ff0000"')
  assert_match(ssvg, 'class="scatter3d%-marker"[^>]*fill="#0000ff"')
  local scene = scatter:to_scene().series[1]
  assert_equal(scene.markersizes[3], 5)
  assert_equal(scene.markerfacecolors[3], "#0000ff")
  assert_error("must have one entry per point", function()
    plt.figure3d():scatter({1,2},{1,2},{1,2},{ markersizes = { 3 } })
  end)
  assert_error("must have one entry per point", function()
    plt.figure3d():scatter({1,2},{1,2},{1,2},{ markerfacecolor = { "#fff" } })
  end)
end)
