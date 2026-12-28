local plt = require("luaplotlib")

test("quiver, polar_quiver, and eventplot accept plural aliases", function()
  local quiver = plt.figure()
  quiver:quiver({ 0, 1 }, { 0, 1 }, { 1, 1 }, { 1, -1 }, {
    colors = { "#ff0000", "#00ff00" },
    alphas = { 0.4, 0.8 },
  })
  local qsvg = quiver:to_svg()
  assert_match(qsvg, 'class="quiver%-head"[^>]*fill="#ff0000"')
  assert_match(qsvg, 'class="quiver%-head"[^>]*fill="#00ff00"')
  assert_match(qsvg, 'class="quiver%-head"[^>]*fill%-opacity="0.4"')
  local qstyle = quiver:to_scene().series[1].style
  assert_equal(qstyle.colors[2], "#00ff00")
  assert_equal(qstyle.alphas[2], 0.8)
  assert_error("must match the number of vectors", function()
    plt.figure():quiver({0,1},{0,1},{1,1},{1,1},{ colors = { "#fff" } })
  end)
  assert_error("must match the number of vectors", function()
    plt.figure():quiver({0,1},{0,1},{1,1},{1,1},{ alphas = { 0.5 } })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_quiver({ 0, 1 }, { 2, 3 }, { 1, 0 }, { 0, 1 }, {
    colors = { "#ff0000", "#00ff00" },
    alphas = { 0.4, 0.8 },
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="polar%-quiver%-head"[^>]*fill="#ff0000"')
  assert_match(psvg, 'class="polar%-quiver%-head"[^>]*fill="#00ff00"')
  assert_match(psvg, 'class="polar%-quiver%-head"[^>]*fill%-opacity="0.4"')
  local pstyle = polar:to_scene().polar.series[1].style
  assert_equal(pstyle.colors[2], "#00ff00")
  assert_equal(pstyle.alphas[2], 0.8)
  assert_error("must match the number of vectors", function()
    plt.figure():polar_quiver({0,1},{1,2},{1,1},{1,1},{ colors = { "#fff" } })
  end)
  assert_error("must match the number of vectors", function()
    plt.figure():polar_quiver({0,1},{1,2},{1,1},{1,1},{ alphas = { 0.5 } })
  end)

  local events = plt.figure()
  events:eventplot({ { 1, 2 }, { 2, 3 } }, { linewidths = { 1, 2 } })
  local esvg = events:to_svg()
  assert_match(esvg, 'class="event"[^>]*data%-row="1"[^>]*stroke%-width="1"')
  assert_match(esvg, 'class="event"[^>]*data%-row="2"[^>]*stroke%-width="2"')
  assert_equal(events:to_scene().series[1].style.linewidths[2], 2)
  assert_error("must have one entry per row", function()
    plt.figure():eventplot({ {1,2}, {2,3} }, { linewidths = { 1 } })
  end)
end)
