local plt = require("luaplotlib")

test("bar and barh value halo opacity accept per-bar arrays", function()
  local fig = plt.figure()
  fig:bar({ 1, 2, 3 }, { 2, 3, 4 }, {
    show_values = true, valuehalocolors = { "#fff", "#fff", "#fff" },
    valuehaloalphas = { 0.2, 0.5, 0.8 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="bar%-value"[^>]*stroke%-opacity="0.2"')
  assert_match(svg, 'class="bar%-value"[^>]*stroke%-opacity="0.8"')
  assert_equal(fig:to_scene().series[1].style.valuehaloalphas[2], 0.5)
  local h = plt.figure()
  h:barh({ 1, 2, 3 }, { 2, 3, 4 }, {
    show_values = true, valuehalocolors = { "#fff", "#fff", "#fff" },
    valuehaloalphas = { 0.2, 0.5, 0.8 },
  })
  local hsvg = h:to_svg()
  assert_match(hsvg, 'class="barh%-value"[^>]*stroke%-opacity="0.2"')
  assert_equal(h:to_scene().series[1].style.valuehaloalphas[3], 0.8)
  assert_error("bar valuehaloalphas must have one value per bar", function()
    local f = plt.figure(); f:bar({ 1, 2 }, { 2, 3 }, { show_values = true,
      valuehalocolors = { "#fff", "#fff" }, valuehaloalphas = { 0.5 } })
  end)
  assert_error("barh valuehaloalphas must have one value per bar", function()
    local f = plt.figure(); f:barh({ 1, 2 }, { 2, 3 }, { show_values = true,
      valuehalocolors = { "#fff", "#fff" }, valuehaloalphas = { 0.5 } })
  end)
end)

test("hist and polar bar halo opacity accept per-element arrays", function()
  local hist = plt.figure()
  hist:hist({ 1, 1, 2, 3 }, { bins = { 1, 2, 3, 4 }, histtype = "bar",
    show_values = true, valuehalocolors = { "#fff", "#fff", "#fff" },
    valuehaloalphas = { 0.2, 0.5, 0.8 } })
  local hsvg = hist:to_svg()
  assert_match(hsvg, 'class="hist%-value"[^>]*stroke%-opacity="0.2"')
  assert_equal(hist:to_scene().series[1].valuehaloalphas[2], 0.5)
  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_bar({ 0, 1, 2 }, { 2, 3, 4 }, {
    show_values = true, valuehalocolors = { "#fff", "#fff", "#fff" },
    valuehaloalphas = { 0.2, 0.5, 0.8 },
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="polar%-bar%-value"[^>]*stroke%-opacity="0.2"')
  assert_equal(polar:to_scene().polar.series[1].valuehaloalphas[3], 0.8)
  assert_error("one entry per bin", function()
    local f = plt.figure(); f:hist({ 1, 2 }, { bins = { 1, 2, 3 },
      histtype = "bar", show_values = true,
      valuehalocolors = { "#fff", "#fff" }, valuehaloalphas = { 0.5 } })
  end)
  assert_error("one entry per bar", function()
    local f = plt.figure({ width = 480, height = 480 })
    f:polar_bar({ 0, 1 }, { 2, 3 }, { show_values = true,
      valuehalocolors = { "#fff", "#fff" }, valuehaloalphas = { 0.5 } })
  end)
end)

test("legend label halo opacity accepts per-entry arrays", function()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 2, 3 }, { label = "line" })
  fig:scatter({ 1, 2 }, { 3, 2 }, { label = "points" })
  fig:legend({ labelhalocolor = "#fff",
    labelhaloalphas = { 0.3, 0.9 } })
  local svg = fig:to_svg()
  assert_match(svg, 'paint%-order="stroke" stroke="#fff" stroke%-width="2.5" stroke%-opacity="0.3"')
  assert_match(svg, 'paint%-order="stroke" stroke="#fff" stroke%-width="2.5" stroke%-opacity="0.9"')
  assert_equal(fig:to_scene().legend_style.labelhaloalphas[2], 0.9)
  assert_error("one entry per label", function()
    local f = plt.figure(); f:plot({ 1, 2 }, { 2, 3 }, { label = "line" })
    f:legend({ labelhalocolor = "#fff", labelhaloalphas = { 0.5, 0.8 } })
  end)
end)
