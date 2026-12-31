local plt = require("luaplotlib")

test("bar, barh, and polar_bar accept valuesizes and valueweights", function()
  local bar = plt.figure()
  bar:bar({ "a", "b" }, { 1, 2 }, {
    show_values = true,
    valuesizes = { 8, 16 },
    valueweights = { "bold", "normal" },
  })
  local bsvg = bar:to_svg()
  assert_match(bsvg, 'class="bar%-value"[^>]*font%-size="8"[^>]*font%-weight="bold"')
  assert_match(bsvg, 'class="bar%-value"[^>]*font%-size="16"')
  local bscene = bar:to_scene().series[1]
  assert_equal(bscene.valuesizes[2], 16)
  assert_equal(bscene.valueweights[1], "bold")
  assert_error("must match the number of bars", function()
    plt.figure():bar({ "a", "b" }, { 1, 2 }, { valuesizes = { 10 } })
  end)
  assert_error("must be 'normal' or 'bold'", function()
    plt.figure():bar({ "a", "b" }, { 1, 2 },
      { valueweights = { "normal", "italic" } })
  end)

  local bh = plt.figure()
  bh:barh({ "a", "b" }, { 1, 2 }, {
    show_values = true,
    valuesizes = { 9, 15 },
    valueweights = { "normal", "bold" },
  })
  local hsvg = bh:to_svg()
  assert_match(hsvg, 'class="barh%-value"[^>]*font%-size="9"')
  assert_match(hsvg, 'class="barh%-value"[^>]*font%-size="15"[^>]*font%-weight="bold"')
  local hscene = bh:to_scene().series[1]
  assert_equal(hscene.valuesizes[2], 15)
  assert_equal(hscene.valueweights[2], "bold")
  assert_error("must match the number of bars", function()
    plt.figure():barh({ "a", "b" }, { 1, 2 }, { valueweights = { "bold" } })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_bar({ 0, 1 }, { 2, 3 }, {
    show_values = true,
    valuesizes = { 7, 14 },
    valueweights = { "bold", "normal" },
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="polar%-bar%-value"[^>]*font%-size="7"[^>]*font%-weight="bold"')
  assert_match(psvg, 'class="polar%-bar%-value"[^>]*font%-size="14"')
  local pscene = polar:to_scene().polar.series[1]
  assert_equal(pscene.valuesizes[2], 14)
  assert_equal(pscene.valueweights[1], "bold")
  assert_error("must match the number of bars", function()
    plt.figure():polar_bar({0,1},{1,2},{ valuesizes = { 10 } })
  end)
  assert_error("must be 'normal' or 'bold'", function()
    plt.figure():polar_bar({0,1},{1,2},
      { valueweights = { "italic", "normal" } })
  end)
end)
