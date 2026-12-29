local plt = require("luaplotlib")

test("hist value labels accept per-bin colors, sizes, weights, and offsets", function()
  local hist = plt.figure()
  hist:hist({ 1, 1, 2, 3, 3 }, {
    bins = 3,
    show_values = true,
    valuecolors = { "#ff0000", "#00ff00", "#0000ff" },
    valuesizes = { 8, 12, 16 },
    valueweights = { "bold", "normal", "bold" },
    valueoffsets = { 2, 6, 10 },
  })
  local svg = hist:to_svg()
  assert_match(svg, 'class="hist%-value"[^>]*font%-size="8"[^>]*fill="#ff0000"[^>]*font%-weight="bold"')
  assert_match(svg, 'class="hist%-value"[^>]*font%-size="12"[^>]*fill="#00ff00"')
  assert_match(svg, 'class="hist%-value"[^>]*font%-size="16"[^>]*fill="#0000ff"[^>]*font%-weight="bold"')
  local scene = hist:to_scene().series[1]
  assert_equal(scene.valuecolors[2], "#00ff00")
  assert_equal(scene.valuesizes[3], 16)
  assert_equal(scene.valueweights[2], "normal")
  assert_equal(scene.valueoffsets[2], 6)
  assert_error("must have one entry per bin", function()
    plt.figure():hist({1,2,3},{ bins=2, valuecolors = { "#fff" } })
  end)
  assert_error("must have one entry per bin", function()
    plt.figure():hist({1,2,3},{ bins=2, valuesizes = { 10 } })
  end)
  assert_error("must have one entry per bin", function()
    plt.figure():hist({1,2,3},{ bins=2, valueweights = { "normal" } })
  end)
  assert_error("must have one entry per bin", function()
    plt.figure():hist({1,2,3},{ bins=2, valueoffsets = { 4 } })
  end)

  local scalar = plt.figure()
  scalar:hist({ 1, 2, 3 }, {
    bins = 2, show_values = true, valueoffset = 7,
  })
  assert_equal(scalar:to_scene().series[1].valueoffset, 7)
  assert_error("must be >= 0", function()
    plt.figure():hist({1,2},{ show_values = true, valueoffset = -1 })
  end)
  assert_error("must be 'normal' or 'bold'", function()
    plt.figure():hist({1,2},{ bins=1, valueweights = { "italic" } })
  end)
end)
