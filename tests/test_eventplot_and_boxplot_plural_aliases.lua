local plt = require("luaplotlib")

test("eventplot and boxplot accept plural style aliases", function()
  local events = plt.figure()
  events:eventplot({ { 1, 2 }, { 2, 3 } }, {
    alphas = { 0.4, 0.8 },
    linestyles = { "dashed", "dotted" },
    capstyles = { "round", "square" },
  })
  local esvg = events:to_svg()
  assert_match(esvg, 'class="event"[^>]*data%-row="1"[^>]*stroke%-opacity="0.4"')
  assert_match(esvg, 'class="event"[^>]*data%-row="2"[^>]*stroke%-opacity="0.8"')
  assert_match(esvg, 'class="event"[^>]*stroke%-dasharray="6 4"')
  assert_match(esvg, 'class="event"[^>]*stroke%-dasharray="1.5 3"')
  assert_match(esvg, 'class="event"[^>]*stroke%-linecap="square"')
  local estyle = events:to_scene().series[1].style
  assert_equal(estyle.alphas[2], 0.8)
  assert_equal(estyle.linestyles[2], "dotted")
  assert_equal(estyle.capstyles[2], "square")
  assert_error("must have one entry per row", function()
    plt.figure():eventplot({ {1,2}, {2,3} }, { alphas = { 0.5 } })
  end)
  assert_error("must have one entry per row", function()
    plt.figure():eventplot({ {1,2}, {2,3} }, { linestyles = { "solid" } })
  end)
  assert_error("must have one entry per row", function()
    plt.figure():eventplot({ {1,2}, {2,3} }, { capstyles = { "round" } })
  end)

  local box = plt.figure()
  box:boxplot({ { 1, 2, 3 }, { 2, 3, 4 } }, {
    showmeans = true, meanline = false,
    meanmarkers = { "square", "diamond" },
    meansizes = { 3, 5 },
  })
  local bsvg = box:to_svg()
  assert_match(bsvg, '<rect class="box%-mean%-marker"[^>]*width="6"')
  assert_match(bsvg, '<polygon class="box%-mean%-marker"')
  local bscene = box:to_scene()
  assert_equal(bscene.series[2].style.meanmarker, "diamond")
  assert_equal(bscene.series[2].style.meansize, 5)
  assert_error("must have one entry per sample", function()
    plt.figure():boxplot({ {1,2}, {1,2} },
      { meanmarkers = { "circle" } })
  end)
  assert_error("must have one entry per sample", function()
    plt.figure():boxplot({ {1,2}, {1,2} }, { meansizes = { 3 } })
  end)
end)
