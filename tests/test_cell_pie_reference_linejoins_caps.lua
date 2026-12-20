local plt = require("luaplotlib")

test("hist2d and hexbin cells accept outline line joins", function()
  local hist = plt.figure()
  hist:hist2d({ 1, 2, 3, 4 }, { 1, 2, 2, 3 }, {
    bins = 2, linejoin = "round",
  })
  assert_match(hist:to_svg(), 'class="hist2d%-cell"[^>]*stroke%-linejoin="round"')
  assert_equal(hist:to_scene().series[1].style.linejoin, "round")

  local hex = plt.figure()
  hex:hexbin({ 1, 2, 3 }, { 1, 2, 3 }, { gridsize = 4, linejoin = "bevel" })
  assert_match(hex:to_svg(), 'class="hexbin%-cell"[^>]*stroke%-linejoin="bevel"')
  assert_equal(hex:to_scene().series[1].style.linejoin, "bevel")
  assert_error("must be miter, round, or bevel", function()
    plt.figure():hist2d({1,2},{1,2},{ linejoin = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure():hexbin({1,2},{1,2},{ linejoin = "bad" })
  end)
end)

test("pie wedges and shadows accept outline line joins", function()
  local fig = plt.figure()
  fig:pie({ 2, 3, 5 }, {
    shadow = true,
    shadow_edgecolor = "#000000", shadow_edgewidth = 1,
    shadow_linejoin = "round",
    linejoin = "bevel",
    linejoins = { "round", "bevel", "round" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="pie%-slice"[^>]*stroke%-linejoin="round"')
  assert_match(svg, 'class="pie%-slice"[^>]*stroke%-linejoin="bevel"')
  assert_match(svg, 'class="pie%-shadow"[^>]*stroke%-linejoin="round"')
  local pie = fig:to_scene().pie
  assert_equal(pie.linejoin, "bevel")
  assert_equal(pie.linejoins[1], "round")
  assert_equal(pie.shadow_linejoin, "round")
  assert_error("must be miter, round, or bevel", function()
    plt.figure():pie({1,2},{ linejoin = "bad" })
  end)
  assert_error("must have one entry per slice", function()
    plt.figure():pie({1,2},{ linejoins = { "round" } })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure():pie({1,2},{ shadow_linejoin = "bad" })
  end)
end)

test("reference lines accept cap styles", function()
  local fig = plt.figure()
  fig:plot({ 1, 2 }, { 2, 3 })
  fig:axhline(2, { capstyle = "round" })
  fig:axvline(1.5, { capstyle = "square" })
  fig:axline(1, 2, 2, 3, { capstyle = "butt" })
  local svg = fig:to_svg()
  assert_match(svg, 'class="reference"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="reference"[^>]*stroke%-linecap="square"')
  assert_match(svg, 'class="reference axline"[^>]*stroke%-linecap="butt"')
  local scene = fig:to_scene()
  assert_equal(scene.series[2].style.capstyle, "round")
  assert_equal(scene.series[4].style.capstyle, "butt")
  assert_error("must be round, butt, or square", function()
    plt.figure():axhline(1, { capstyle = "bad" })
  end)
end)
