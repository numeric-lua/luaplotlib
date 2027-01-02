local plt = require("luaplotlib")

test("scatter and polar_scatter accept edge/markeredge aliases", function()
  local scatter = plt.figure()
  scatter:scatter({ 1, 2 }, { 2, 3 }, {
    edgecolor = "#111111", edgewidth = 3,
  })
  assert_match(scatter:to_svg(), 'class="point"[^>]*stroke="#111111" stroke%-width="3"')
  scatter = plt.figure()
  scatter:scatter({ 1, 2 }, { 2, 3 }, {
    edgecolors = { "#111111", "#222222" },
    edgewidths = { 1, 4 },
  })
  local svg = scatter:to_svg()
  assert_match(svg, 'class="point"[^>]*stroke="#111111" stroke%-width="1"')
  assert_match(svg, 'class="point"[^>]*stroke="#222222" stroke%-width="4"')
  assert_error("must match the number of points", function()
    plt.figure():scatter({1,2},{1,2},{ edgewidths = { 1 } })
  end)

  scatter = plt.figure()
  scatter:scatter({ 1, 2 }, { 2, 3 }, {
    markeredgecolor = "#334155", markeredgewidth = 2,
  })
  assert_match(scatter:to_svg(), 'class="point"[^>]*stroke="#334155" stroke%-width="2"')
  scatter = plt.figure()
  scatter:scatter({ 1, 2 }, { 2, 3 }, {
    markeredgecolors = { "#334155", "#475569" },
    markeredgewidths = { 2, 5 },
  })
  svg = scatter:to_svg()
  assert_match(svg, 'class="point"[^>]*stroke="#334155" stroke%-width="2"')
  assert_match(svg, 'class="point"[^>]*stroke="#475569" stroke%-width="5"')
  assert_error("must match the number of points", function()
    plt.figure():scatter({1,2},{1,2},{ markeredgecolors = { "#fff" } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():scatter({1,2},{1,2},{ markeredgewidths = { 1 } })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_scatter({ 0, 1 }, { 2, 3 }, {
    edgecolor = "#111111", edgewidths = { 1, 3 },
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="point"[^>]*stroke="#111111" stroke%-width="1"')
  assert_match(psvg, 'class="point"[^>]*stroke="#111111" stroke%-width="3"')
  polar = plt.figure({ width = 480, height = 480 })
  polar:polar_scatter({ 0, 1 }, { 2, 3 }, {
    markeredgecolors = { "#334155", "#475569" },
    markeredgewidth = 4,
  })
  psvg = polar:to_svg()
  assert_match(psvg, 'class="point"[^>]*stroke="#334155" stroke%-width="4"')
  assert_match(psvg, 'class="point"[^>]*stroke="#475569" stroke%-width="4"')
  assert_error("must match the number of points", function()
    plt.figure():polar_scatter({0,1},{1,2},{ edgewidths = { 1 } })
  end)
  assert_error("must match the number of points", function()
    plt.figure():polar_scatter({0,1},{1,2},{ markeredgecolors = { "#fff" } })
  end)
end)
