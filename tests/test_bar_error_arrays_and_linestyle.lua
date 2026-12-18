local plt = require("luaplotlib")

test("bar error lines and caps accept per-bar styles", function()
  local fig = plt.figure()
  fig:bar({ 1, 2 }, { 3, 4 }, {
    yerr = { 0.5, 0.7 },
    elinestyle = "solid", elinestyles = { "dashed", "dotted" },
    errorcapstyle = "round", errorcapstyles = { "round", "square" },
    capsize = 4,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="bar%-error"[^>]*stroke%-dasharray="6 4" stroke%-linecap="round"')
  assert_match(svg, 'class="bar%-error"[^>]*stroke%-dasharray="2 3" stroke%-linecap="square"')
  assert_match(svg, 'class="bar%-error%-cap"[^>]*stroke%-linecap="square"')
  local scene = fig:to_scene()
  local series = scene.series[1]
  assert_equal(series.elinestyles[1], "dashed")
  assert_equal(series.errorcapstyles[2], "square")
  assert_error("one value per bar", function()
    local f = plt.figure(); f:bar({1,2},{3,4},{ yerr={0.5,0.5},
      elinestyles = { "dashed" } })
  end)
  assert_error("one value per bar", function()
    local f = plt.figure(); f:bar({1,2},{3,4},{ yerr={0.5,0.5},
      errorcapstyles = { "round" } })
  end)
  assert_error("must be round, butt, or square", function()
    local f = plt.figure(); f:bar({1,2},{3,4},{ yerr={0.5,0.5},
      errorcapstyles = { "round", "bad" } })
  end)
  assert_error("require yerr", function()
    local f = plt.figure(); f:bar({1,2},{3,4},{ elinestyles = { "dashed", "dotted" } })
  end)
end)

test("barh error lines and caps accept per-bar styles", function()
  local fig = plt.figure()
  fig:barh({ "a", "b" }, { 3, 4 }, {
    xerr = { 0.5, 0.7 },
    elinestyle = "solid", elinestyles = { "dotted", "dashed" },
    errorcapstyle = "round", errorcapstyles = { "butt", "square" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="barh%-error"[^>]*stroke%-dasharray="2 3" stroke%-linecap="butt"')
  assert_match(svg, 'class="barh%-error"[^>]*stroke%-dasharray="6 4" stroke%-linecap="square"')
  local series = fig:to_scene().series[1]
  assert_equal(series.elinestyles[2], "dashed")
  assert_equal(series.errorcapstyles[2], "square")
  assert_error("one value per bar", function()
    local f = plt.figure(); f:barh({"a","b"},{3,4},{ xerr={0.5,0.5},
      elinestyles = { "dashed" } })
  end)
  assert_error("must be round, butt, or square", function()
    local f = plt.figure(); f:barh({"a","b"},{3,4},{ xerr={0.5,0.5},
      errorcapstyles = { "bad", "round" } })
  end)
  assert_error("require xerr", function()
    local f = plt.figure(); f:barh({"a","b"},{3,4},{ elinestyles = { "dashed", "dotted" } })
  end)
end)

test("bar and barh accept scalar linestyle fallback", function()
  local fig = plt.figure()
  fig:bar({ 1, 2 }, { 3, 4 }, { linestyle = "dashed" })
  fig:barh({ "a", "b" }, { 2, 3 }, { linestyle = "dotted" })
  local svg = fig:to_svg()
  assert_match(svg, 'class="bar"[^>]*stroke%-dasharray="6 4"')
  assert_match(svg, 'class="barh"[^>]*stroke%-dasharray="2 3"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.linestyle, "dashed")
  assert_equal(scene.series[2].style.linestyle, "dotted")
  assert_error("must be solid, dashed, or dotted", function()
    local f = plt.figure(); f:bar({1},{2},{ linestyle = "bad" })
  end)
  assert_error("must be solid, dashed, or dotted", function()
    local f = plt.figure(); f:barh({"a"},{2},{ linestyle = "bad" })
  end)
end)
