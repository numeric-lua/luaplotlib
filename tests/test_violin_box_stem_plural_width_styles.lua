local plt = require("luaplotlib")

test("violin, boxplot, and stem accept linewidths/linestyles aliases", function()
  local violin = plt.figure()
  violin:violinplot({ { 1, 2, 3 }, { 2, 3, 4 } }, {
    linewidths = { 1, 3 },
    linestyles = { "dashed", "dotted" },
  })
  local vsvg = violin:to_svg()
  assert_match(vsvg, 'class="violin%-body"[^>]*stroke%-width="1"[^>]*stroke%-dasharray="6 4"')
  assert_match(vsvg, 'class="violin%-body"[^>]*stroke%-width="3"[^>]*stroke%-dasharray="2 3"')
  assert_error("must match the number of samples", function()
    plt.figure():violinplot({ {1,2}, {1,2} }, { linewidths = { 1 } })
  end)
  assert_error("must match the number of samples", function()
    plt.figure():violinplot({ {1,2}, {1,2} }, { linestyles = { "solid" } })
  end)

  local box = plt.figure()
  box:boxplot({ { 1, 2, 3 }, { 2, 3, 4 } }, {
    linewidths = { 1, 3 },
    linestyles = { "dashed", "dotted" },
  })
  local bsvg = box:to_svg()
  assert_match(bsvg, '<rect class="box"[^>]*stroke%-width="1" stroke%-dasharray="6 4"')
  assert_match(bsvg, '<rect class="box"[^>]*stroke%-width="3" stroke%-dasharray="2 3"')
  assert_error("must have one entry per sample", function()
    plt.figure():boxplot({ {1,2}, {1,2} }, { linewidths = { 1 } })
  end)
  assert_error("must have one entry per sample", function()
    plt.figure():boxplot({ {1,2}, {1,2} }, { linestyles = { "solid" } })
  end)

  local stem = plt.figure()
  stem:stem({ 1, 2 }, { 2, 3 }, { linewidths = { 1, 3 } })
  local ssvg = stem:to_svg()
  assert_match(ssvg, 'class="stem%-line"[^>]*stroke%-width="1"')
  assert_match(ssvg, 'class="stem%-line"[^>]*stroke%-width="3"')
  assert_error("must match the number of points", function()
    plt.figure():stem({1,2},{1,2},{ linewidths = { 1 } })
  end)
end)
