local plt = require("luaplotlib")

test("bar, barh, and polar_bar accept value alpha options", function()
  local bar = plt.figure()
  bar:bar({ "a", "b" }, { 1, 2 }, {
    show_values = true, valuealpha = 0.5,
  })
  assert_match(bar:to_svg(), 'class="bar%-value"[^>]*fill%-opacity="0.5"')
  bar = plt.figure()
  bar:bar({ "a", "b" }, { 1, 2 }, {
    show_values = true, valuealphas = { 0.3, 0.8 },
  })
  local bsvg = bar:to_svg()
  assert_match(bsvg, 'class="bar%-value"[^>]*fill%-opacity="0.3"')
  assert_match(bsvg, 'class="bar%-value"[^>]*fill%-opacity="0.8"')
  assert_equal(bar:to_scene().series[1].valuealphas[2], 0.8)
  assert_error("must match the number of bars", function()
    plt.figure():bar({ "a", "b" }, { 1, 2 }, { valuealphas = { 0.5 } })
  end)
  assert_error("must be <= 1", function()
    plt.figure():bar({ "a", "b" }, { 1, 2 },
      { valuealphas = { 0.5, 2 } })
  end)

  local bh = plt.figure()
  bh:barh({ "a", "b" }, { 1, 2 }, {
    show_values = true, valuealpha = 0.4,
  })
  assert_match(bh:to_svg(), 'class="barh%-value"[^>]*fill%-opacity="0.4"')
  bh = plt.figure()
  bh:barh({ "a", "b" }, { 1, 2 }, {
    show_values = true, valuealphas = { 0.25, 0.75 },
  })
  local hsvg = bh:to_svg()
  assert_match(hsvg, 'class="barh%-value"[^>]*fill%-opacity="0.25"')
  assert_match(hsvg, 'class="barh%-value"[^>]*fill%-opacity="0.75"')
  assert_equal(bh:to_scene().series[1].valuealphas[2], 0.75)
  assert_error("must match the number of bars", function()
    plt.figure():barh({ "a", "b" }, { 1, 2 }, { valuealphas = { 0.5 } })
  end)

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_bar({ 0, 1 }, { 2, 3 }, {
    show_values = true, valuealpha = 0.6,
  })
  assert_match(polar:to_svg(),
    'class="polar%-bar%-value"[^>]*fill%-opacity="0.6"')
  polar = plt.figure({ width = 480, height = 480 })
  polar:polar_bar({ 0, 1 }, { 2, 3 }, {
    show_values = true, valuealphas = { 0.35, 0.85 },
  })
  local psvg = polar:to_svg()
  assert_match(psvg, 'class="polar%-bar%-value"[^>]*fill%-opacity="0.35"')
  assert_match(psvg, 'class="polar%-bar%-value"[^>]*fill%-opacity="0.85"')
  assert_equal(polar:to_scene().polar.series[1].valuealphas[2], 0.85)
  assert_error("must match the number of bars", function()
    plt.figure():polar_bar({0,1},{1,2},{ valuealphas = { 0.5 } })
  end)
end)
