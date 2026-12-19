local plt = require("luaplotlib")

test("annotation backgrounds accept line joins and caps", function()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 2, 3 })
  fig:annotate("note", 1.5, 2.5, {
    backgroundcolor = "#ffffff", backgroundedgecolor = "#000000",
    backgroundlinewidth = 1, backgroundlinejoin = "round",
    backgroundlinecap = "square",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="annotation%-background"[^>]*stroke%-linejoin="round"[^>]*stroke%-linecap="square"')
  local bg = fig:to_scene().annotations[1].background
  assert_equal(bg.linejoin, "round")
  assert_equal(bg.linecap, "square")
  assert_error("must be miter, round, or bevel", function()
    local f = plt.figure()
    f:annotate("n", 1, 2, { backgroundcolor = "#fff",
      backgroundlinejoin = "bad" })
  end)
  assert_error("must be round, butt, or square", function()
    local f = plt.figure()
    f:annotate("n", 1, 2, { backgroundcolor = "#fff",
      backgroundlinecap = "bad" })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar({ 0, 1 }, { 2, 3 })
  polar:annotate("p", 0.5, 2.2, {
    backgroundcolor = "#ffffff", backgroundedgecolor = "#000000",
    backgroundlinejoin = "bevel", backgroundlinecap = "round",
  })
  assert_match(polar:to_svg(), 'class="annotation%-background"[^>]*stroke%-linejoin="bevel"[^>]*stroke%-linecap="round"')
end)

test("eventplot accepts per-row capstyle tables and per-event eventcapstyles", function()
  local fig = plt.figure()
  fig:eventplot({ { 1, 2 }, { 2.5, 3.5 } }, {
    capstyle = { "round", "square" },
    eventcapstyles = { "butt", "round", "square", "butt" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="event"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="event"[^>]*stroke%-linecap="square"')
  local scene = fig:to_scene()
  local style = scene.series[1].style
  assert_equal(style.capstyle, "round")
  assert_equal(style.capstyles[2], "square")
  assert_equal(scene.series[1].eventcapstyles[3], "square")
  assert_error("one entry per row", function()
    plt.figure():eventplot({ {1}, {2} }, { capstyle = { "round" } })
  end)
  assert_error("one entry per event", function()
    plt.figure():eventplot({ {1,2},{3,4} }, { eventcapstyles = { "round" } })
  end)
  assert_error("must be round, butt, or square", function()
    plt.figure():eventplot({ {1} }, { eventcapstyles = { "bad" } })
  end)
end)

test("fill_between and fill_betweenx accept edgealpha", function()
  local fig = plt.figure()
  fig:fill_between({ 1, 2, 3 }, { 1, 2, 1 }, { 2, 3, 2 }, {
    alpha = 0.8, edgealpha = 0.4,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="fill%-between"[^>]*fill%-opacity="0.8"[^>]*stroke%-opacity="0.4"')
  assert_equal(fig:to_scene().series[1].style.edgealpha, 0.4)

  local figx = plt.figure()
  figx:fill_betweenx({ 1, 2, 3 }, { 1, 2, 1 }, { 2, 3, 2 }, {
    alpha = 0.75, edgealpha = 0.35,
  })
  assert_match(figx:to_svg(), 'class="fill%-betweenx"[^>]*fill%-opacity="0.75"[^>]*stroke%-opacity="0.35"')
  assert_equal(figx:to_scene().series[1].style.edgealpha, 0.35)

  assert_error("must be <= 1", function()
    plt.figure():fill_between({1,2},{1,2},{2,3},{ edgealpha = 2 })
  end)
  assert_error("must be <= 1", function()
    plt.figure():fill_betweenx({1,2},{1,2},{2,3},{ edgealpha = 2 })
  end)
end)
