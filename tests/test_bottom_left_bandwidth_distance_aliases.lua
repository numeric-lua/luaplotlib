local plt = require("luaplotlib")

test("bar bottoms, barh lefts, violin bandwidths, and pie distances aliases", function()
  local bar = plt.figure()
  bar:bar({ "a", "b" }, { 1, 2 }, { bottoms = { 1, 2 } })
  assert_equal(bar:to_scene().series[1].bottom[2], 2)
  assert_error("must match the number of bars", function()
    plt.figure():bar({ "a", "b" }, { 1, 2 }, { bottoms = { 1 } })
  end)

  local barh = plt.figure()
  barh:barh({ "a", "b" }, { 1, 2 }, { lefts = { 1, 2 } })
  assert_equal(barh:to_scene().series[1].lefts[2], 2)
  assert_error("must match the number of bars", function()
    plt.figure():barh({ "a", "b" }, { 1, 2 }, { lefts = { 1 } })
  end)

  local violin = plt.figure()
  violin:violinplot({ { 1, 2, 3 }, { 2, 3, 4 } }, {
    bandwidths = { 0.3, 0.6 },
  })
  local vscene = violin:to_scene()
  assert_true(math.abs(vscene.series[1].bandwidth - 0.3) < 1e-9)
  assert_true(math.abs(vscene.series[2].bandwidth - 0.6) < 1e-9)
  assert_error("must match the number of samples", function()
    plt.figure():violinplot({ {1,2}, {1,2} }, { bandwidths = { 0.3 } })
  end)

  local pie = plt.figure()
  pie:pie({ 1, 2 }, {
    labels = { "a", "b" },
    labeldistances = { 1.1, 1.3 },
    pctdistances = { 0.5, 0.7 },
  })
  local pscene = pie:to_scene().pie
  assert_equal(pscene.labeldistances[2], 1.3)
  assert_equal(pscene.pctdistances[2], 0.7)
  assert_error("must have one entry per slice", function()
    plt.figure():pie({ 1, 2 }, { labeldistances = { 1.1 } })
  end)
  assert_error("must have one entry per slice", function()
    plt.figure():pie({ 1, 2 }, { pctdistances = { 0.5 } })
  end)
end)
